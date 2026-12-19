class Bazel < Formula
  desc "Google's own build tool"
  homepage "https://bazel.build/"
  url "https://github.com/bazelbuild/bazel/releases/download/9.4.0/bazel-9.4.0-dist.zip"
  sha256 "56d5b5ed0f5a3d7abbc4260d011b08fed3f2f48f1e61682cde0630d4cb313bd3"
  license "Apache-2.0"
  compatibility_version 1

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "0cd22592df20d2e7e6ac6a3d1bfe5cce8d757b5825f2afceb5b5db7fb4032f9b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0479ecbe9f740730592b282fff57e46c96eb18bca293e496e4358c1c90c7fe98"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cf606f1d14ec66f4ab8aa3f977795cb5e47c009ddf824d474b4313bcb97dc16b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "aaf7705bf2834a561aa7600594f79651737f47694bed9af38fdb6cdc9c4e50a0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "54a8189446e66e2ee75f6ebe17d40029762acaa944e664a5a0042cae5d254742"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "1f9c2682bd476f6dd1826dcecf92fd9542197ad20b24ececda822fd3c20769d3"
  end

  depends_on "openjdk@21"

  uses_from_macos "python" => :build
  uses_from_macos "unzip"
  uses_from_macos "zip"

  on_linux do
    # We use a workaround to prevent modification of the `bazel-real` binary
    # but this means brew cannot rewrite paths for non-default prefix
    pour_bottle? only_if: :default_prefix

    on_arm do
      # Workaround for "/usr/bin/ld.gold: internal error in try_fix_erratum_843419_optimized"
      # Issue ref: https://sourceware.org/bugzilla/show_bug.cgi?id=31182
      depends_on "lld" => :build
    end
  end

  conflicts_with "bazelisk", because: "Bazelisk replaces the bazel binary"

  allow_network_access! :test

  def bazel_real
    libexec/"bin/bazel-real"
  end

  def install
    java_home_env = Language::Java.java_home_env("21")

    ENV["EMBED_LABEL"] = "#{version} #{tap.user}"
    # Force Bazel ./compile.sh to put its temporary files in the buildpath
    ENV["BAZEL_WRKDIR"] = buildpath/"work"
    # Force Bazel to use brewed OpenJDK and PATH
    extra_bazel_args = %w[--tool_java_runtime_version=local_jdk --action_env=PATH --host_action_env=PATH --isatty=no]
    extra_bazel_args << "--macos_minimum_os=#{MacOS.version}" if OS.mac?
    # Bootstrap skips .bazelrc, which disables apple_support's layering_check that grpc fails
    extra_bazel_args << "--repo_env=APPLE_SUPPORT_LAYERING_CHECK_BETA=0" if OS.mac?
    ENV.merge! java_home_env.transform_keys(&:to_s)
    # Bazel clears environment variables which breaks superenv shims
    ENV.remove "PATH", Superenv.shims_path

    # Workaround to build zlib < 1.3.1 with Apple Clang 1700
    # https://releases.llvm.org/18.1.0/tools/clang/docs/ReleaseNotes.html#clang-frontend-potentially-breaking-changes
    # Issue ref: https://github.com/bazelbuild/bazel/issues/25124
    if DevelopmentTools.clang_build_version >= 1700
      extra_bazel_args += %w[--copt=-fno-define-target-os-macros --host_copt=-fno-define-target-os-macros]
    end

    # Set dynamic linker similar to cc shim so that bottle works on older Linux
    if OS.linux? && build.bottle? && ENV["HOMEBREW_DYNAMIC_LINKER"]
      extra_bazel_args << "--linkopt=-Wl,--dynamic-linker=#{ENV["HOMEBREW_DYNAMIC_LINKER"]}"
    end

    if OS.linux? && Hardware::CPU.arm64?
      extra_bazel_args << "--linkopt=-fuse-ld=lld"
      extra_bazel_args << "--host_linkopt=-fuse-ld=lld"
    end

    ENV["EXTRA_BAZEL_ARGS"] = extra_bazel_args.join(" ")

    # FIXME: The `brew test` sandbox blocks notifyd, so the test-only memory pressure notification aborts the server.
    # Remove once the sandbox allows `com.apple.system.notification_center`.
    inreplace "src/main/native/darwin/system_memory_pressure_jni.cc",
              "BAZEL_CHECK_EQ(status, NOTIFY_STATUS_OK);", "(void)status;"

    (buildpath/"sources").install buildpath.children

    cd "sources" do
      system "./compile.sh"

      generate_completions_from_executable("./output/bazel", "--batch", "help", "completion", shells: [:bash])
      with_env(PYTHONPATH: "third_party/py/abseil") do
        system "python3", "scripts/generate_fish_completion.py", "--bazel=output/bazel", "--output=bazel.fish"
      end
      fish_completion.install "bazel.fish"
      zsh_completion.install "scripts/zsh_completion/_bazel"

      bin.install "scripts/packages/bazel.sh" => "bazel"
      ln_s bazel_real, bin/"bazel-#{version}"
      (libexec/"bin").install "output/bazel" => "bazel-real"
      bin.env_script_all_files libexec/"bin", java_home_env
    end

    # Workaround to avoid breaking the zip-appended `bazel-real` binary.
    # Can remove if brew correctly handles these binaries or if upstream
    # provides an alternative in https://github.com/bazelbuild/bazel/issues/11842
    if OS.linux? && build.bottle?
      Utils::Gzip.compress(bazel_real)
      bazel_real.write <<~SHELL
        #!/bin/bash
        echo 'ERROR: Need to run `brew postinstall #{name}`' >&2
        exit 1
      SHELL
      bazel_real.chmod 0755
    end
  end

  post_install_steps do
    install_gzipped_executable "bin/bazel-real.gz", "bin/bazel-real",
                                  source_base: :libexec, target_base: :libexec
  end

  test do
    (testpath/"MODULE.bazel").write <<~STARLARK
      bazel_dep(name = "rules_java", version = "9.5.0")
    STARLARK

    (testpath/"ProjectRunner.java").write <<~JAVA
      public class ProjectRunner {
        public static void main(String args[]) {
          System.out.println("Hi!");
        }
      }
    JAVA

    (testpath/"BUILD").write <<~STARLARK
      load("@rules_java//java:defs.bzl", "java_binary")

      java_binary(
        name = "bazel-test",
        srcs = glob(["*.java"]),
        main_class = "ProjectRunner",
      )
    STARLARK

    # Explicitly disable repo contents cache
    system bin/"bazel", "build", "//:bazel-test", "--repo_contents_cache="
    assert_equal "Hi!\n", shell_output("bazel-bin/bazel-test")

    # Verify that `bazel` invokes Bazel's wrapper script, which delegates to
    # project-specific `tools/bazel` if present. Invoking `bazel-VERSION`
    # bypasses this behavior.
    (testpath/"tools/bazel").write <<~SHELL
      #!/bin/bash
      echo "stub-wrapper"
      exit 1
    SHELL
    (testpath/"tools/bazel").chmod 0755

    assert_equal "stub-wrapper\n", shell_output("#{bin}/bazel --version", 1)
    assert_match "bazel #{version}", shell_output("#{bin}/bazel-#{version} --version")
  end
end
