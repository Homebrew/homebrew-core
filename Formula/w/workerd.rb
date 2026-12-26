class Workerd < Formula
  desc "JavaScript and WebAssembly runtime for Cloudflare Workers"
  homepage "https://github.com/cloudflare/workerd"
  url "https://github.com/cloudflare/workerd/archive/refs/tags/v1.20261223.1.tar.gz"
  sha256 "cf61a2b79fd908035c3607c7d978a2c9b96f69b9efbfcaf5783bf2a25a236752"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/cloudflare/workerd.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "cf1f0321d3ab604fee0f6bfe5d75a6ebef55df7df31cbc3ebcefeb1c208bd29c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "02b7a4d8dc5b65dd5d9d4673cb057b4fa5eb392c0d895810acdcdce54d801e57"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "02b7a4d8dc5b65dd5d9d4673cb057b4fa5eb392c0d895810acdcdce54d801e57"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6c597e19ad9cba11defcb9a663f3aac5028672a4cf25f52df8f4f7788b0d60b5"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "034f701ddb51ee4cedd431004aed9b0f0da178ec255c2d154c30c04e3f809693"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "8e357b7d800c4cdd8dbae7d32d2e153b348b3da93abda61915081bfcf3b44cd3"
  end

  depends_on "bazel" => :build
  depends_on "python@3.14" => :build
  depends_on "tcl-tk" => :build

  on_macos do
    depends_on macos: :tahoe # upstream only supports building with Xcode 27
  end

  on_linux do
    depends_on "lld" => :build
    depends_on "llvm" => :build
  end

  # Bazel downloads build dependencies, and the test serves HTTP locally.
  allow_network_access! [:build, :test]

  def install
    # Use Homebrew's Bazel instead of the repository-pinned version.
    rm ".bazelversion"

    ENV.remove "PATH", Superenv.shims_path

    if OS.linux?
      ENV.prepend_path "PATH", formula_opt_bin("llvm")

      # Build with Homebrew's LLVM, lld and the host's C library instead of a downloaded LLVM
      # release and Chromium's Debian sysroot.
      inreplace "build/deps/llvm.MODULE.bazel" do |s|
        s.gsub!("llvm_version = LLVM_VERSION,", <<~STARLARK.chomp)
          llvm_version = "#{Formula["llvm"].version}",
              linker = {"": "#{formula_opt_bin("lld")}/ld.lld"},
        STARLARK
        s.gsub!(/^llvm\.sysroot\(\n.*?^\)\n/m, "")
        s.gsub!(/, "llvm_linux_\w+_llvm"/, "")
      end
      (buildpath/"build/deps/llvm.MODULE.bazel").append_lines <<~STARLARK
        llvm.toolchain_root(name = "llvm_linux_x86_64", path = "#{formula_opt_prefix("llvm")}")
        llvm.toolchain_root(name = "llvm_linux_aarch64", path = "#{formula_opt_prefix("llvm")}")
      STARLARK

      # Generate the BoringSSL bindings with Homebrew's libclang and the host's headers too.
      inreplace "build/deps/rust.MODULE.bazel" do |s|
        s.gsub!(/^crate\.annotation_select\(\n.*?^\)\n/m, "")
        s.gsub!(/^    "(?:llvm|sysroot)_linux_\w+",\n/, "")
        s.gsub! '"BORING_BSSL_NO_LINK": "1",', <<~STARLARK.chomp
          "BORING_BSSL_NO_LINK": "1",
                  "LIBCLANG_PATH": "#{formula_opt_lib("llvm")}",
        STARLARK
      end
    end

    # Homebrew's Bazel reports a different version string from upstream's, which changes module
    # extension digests in `MODULE.bazel.lock`, so let Bazel refresh it instead of failing.
    args = %W[
      --config=release
      --jobs=#{ENV.make_jobs}
      --lockfile_mode=update
      --repo_contents_cache=
      --action_env=PATH=#{ENV["PATH"]}
      --host_action_env=PATH=#{ENV["PATH"]}
    ]
    # Avoid malformed Rust proc-macro libraries from debug stripping on macOS 27.
    args << "--@rules_rust//:extra_exec_rustc_flag=-Cstrip=none" if OS.mac?

    # workerd's supported build compiles V8 and SQLite itself with patches that aren't upstream
    # (`patches/v8`, `patches/sqlite`), so it can't use the `v8` or `sqlite` formulae.
    system "bazel", "--output_user_root=#{buildpath}/bazel-output", "build", *args,
                    "//src/workerd/server:workerd"
    bin.install "bazel-bin/src/workerd/server/workerd"
  end

  test do
    (testpath/"worker.js").write <<~JS
      export default {
        async fetch() {
          return new Response("Hello from workerd!");
        }
      };
    JS
    port = free_port
    (testpath/"config.capnp").write <<~CAPNP
      using Workerd = import "/workerd/workerd.capnp";
      const config :Workerd.Config = (
        services = [(name = "main", worker = (
          modules = [(name = "worker.js", esModule = embed "worker.js")],
          compatibilityDate = "2026-10-06",
        ))],
        sockets = [(name = "http", address = "127.0.0.1:#{port}", http = (), service = "main")],
      );
    CAPNP

    pid = spawn bin/"workerd", "serve", "config.capnp"
    begin
      assert_equal "Hello from workerd!", shell_output("curl --silent --retry 5 --retry-connrefused " \
                                                       "--retry-delay 1 http://127.0.0.1:#{port}")
    ensure
      Process.kill("TERM", pid)
      Process.wait(pid)
    end
  end
end
