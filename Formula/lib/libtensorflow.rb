class Libtensorflow < Formula
  desc "C interface for Google's OS library for Machine Intelligence"
  homepage "https://www.tensorflow.org/"
  url "https://github.com/tensorflow/tensorflow/archive/refs/tags/v2.22.1.tar.gz"
  sha256 "bab727610c4ba0b825d5d6d6b8c316fe18614dcaef3244394322f3a63968d607"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "44100d2becd4583081b1ea46ac1810cf821bc290f48356b4ded41ce1b20bbfa1"
    sha256 cellar: :any,                 arm64_golden_gate: "8caf226d287d5c4b323afce85306af400287c27db1176b622c63b0270c2b74be"
    sha256 cellar: :any,                 arm64_tahoe:       "d49040e3f4b16f56563c43d8bd11e62cc57cda90aea44c8575cffb243519435e"
    sha256 cellar: :any,                 arm64_sequoia:     "cfaf5f74419f9cf48d2e42382a26879b52d6d7a28b2a9a74e868adb0e6848a81"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4531a12008e7f304ac5809561d9c5e06e96ddfd16ebec40be049a194e01b835b"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "f4baeacabaab206605c2dd576fbb057a7f36a69fedcf764f6fcf65ebae70083e"
  end

  depends_on "bazel@7" => :build # TODO: `bazel@8` in 2.23 - https://github.com/tensorflow/tensorflow/pull/129584
  depends_on "numpy" => :build
  depends_on "python@3.14" => :build

  on_macos do
    depends_on "gnu-getopt" => :build
  end

  resource "homebrew-test-model", :test do
    url "https://github.com/tensorflow/models/raw/v1.13.0/samples/languages/java/training/model/graph.pb"
    sha256 "147fab50ddc945972818516418942157de5e7053d4b67e7fca0b0ada16733ecb"
  end

  deny_network_access!

  # //tensorflow/tools/lib_package:libtensorflow target was removed in 2.20.0.
  # For now, the deps used by original target still exist so use those to build.
  # https://github.com/tensorflow/tensorflow/commit/724f36e00941ad3abf3c32209adc2ee186602b70
  def libtensorflow_deps
    %w[
      cheaders
      clib
      clicenses
      eager_cheaders
    ]
  end

  def bazel_targets
    %w[
      //tensorflow/tools/benchmark:benchmark_model
      //tensorflow/tools/graph_transforms:summarize_graph
      //tensorflow/tools/graph_transforms:transform_graph
    ] + libtensorflow_deps.map { |dep| "//tensorflow/tools/lib_package:#{dep}" }
  end

  def fetch
    optflag = ENV["HOMEBREW_OPTFLAGS"].presence
    optflag ||= if Hardware::CPU.arm? && OS.mac?
      "-mcpu=apple-m1"
    else
      "-march=native"
    end
    ENV["CC_OPT_FLAGS"] = optflag
    ENV["PYTHON_BIN_PATH"] = python3
    ENV["USE_DEFAULT_PYTHON_LIB_PATH"] = "1"
    ENV["TF_NEED_CUDA"] = "0"
    ENV["TF_NEED_MPI"] = "0"
    ENV["TF_NEED_ROCM"] = "0"
    ENV["TF_NEED_CLANG"] = "0" if OS.linux?
    ENV["TF_DOWNLOAD_CLANG"] = "0"
    ENV["TF_SET_ANDROID_WORKSPACE"] = "0"
    ENV["TF_CONFIGURE_IOS"] = "0"

    # Build with brew Bazel rather than Bazelisk downloading it
    rm ".bazelversion"

    # Shared options needed by fetch and build
    (buildpath/".bazelrc.user").write <<~STARLARK
      common --config=monolithic
      common --repo_env=USE_PYWRAP_RULES=
      common --repo_env=ML_WHEEL_TYPE=release
    STARLARK

    system "./configure"
    system "bazel", "fetch", *bazel_targets
  end

  def install
    # Bazel clears environment variables which breaks superenv shims.
    # Bazel already dodges our superenv on macOS by using its own shim.
    ENV.remove "PATH", Superenv.shims_path if OS.linux?

    bazel_args = %W[
      --jobs=#{ENV.make_jobs}
      --compilation_mode=opt
      --linkopt=-Wl,-rpath,#{rpath}
      --nofetch
      --verbose_failures
    ]
    # Bazel's Apple toolchain passes an explicit `-target` whose macOS version defaults
    # to the SDK version, so bottles would carry the builder's SDK as their minimum OS.
    # Pin it so LC_BUILD_VERSION matches the macOS the bottle is built for.
    bazel_args << "--macos_minimum_os=#{MacOS.version}" if OS.mac?
    system "bazel", "--batch", "build", *bazel_args, *bazel_targets

    bin.install %w[
      bazel-bin/tensorflow/tools/benchmark/benchmark_model
      bazel-bin/tensorflow/tools/graph_transforms/summarize_graph
      bazel-bin/tensorflow/tools/graph_transforms/transform_graph
    ]
    libtensorflow_deps.each do |dep|
      system "tar", "-C", prefix, "-xf", "bazel-bin/tensorflow/tools/lib_package/#{dep}.tar"
    end

    ENV.prepend_path "PATH", formula_opt_prefix("gnu-getopt")/"bin" if OS.mac?
    system "tensorflow/c/generate-pc.sh", "--prefix", opt_prefix, "--version", version.to_s
    (lib/"pkgconfig").install "tensorflow.pc"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <stdio.h>
      #include <tensorflow/c/c_api.h>
      int main() {
        printf("%s", TF_Version());
      }
    C

    system ENV.cc, "test.c", "-L#{lib}", "-ltensorflow", "-o", "test_tf"
    assert_equal version, shell_output("./test_tf")

    resource("homebrew-test-model").stage(testpath)

    summarize_graph_output = shell_output("#{bin}/summarize_graph --in_graph=#{testpath}/graph.pb 2>&1")
    variables_match = /Found \d+ variables:.+$/.match(summarize_graph_output)
    refute_nil variables_match, "Unexpected stdout from summarize_graph for graph.pb (no found variables)"
    variables_names = variables_match[0].scan(/name=([^,]+)/).flatten.sort

    transform_command = %W[
      #{bin}/transform_graph
      --in_graph=#{testpath}/graph.pb
      --out_graph=#{testpath}/graph-new.pb
      --inputs=n/a
      --outputs=n/a
      --transforms="obfuscate_names"
      2>&1
    ].join(" ")
    shell_output(transform_command)

    assert_path_exists testpath/"graph-new.pb", "transform_graph did not create an output graph"

    new_summarize_graph_output = shell_output("#{bin}/summarize_graph --in_graph=#{testpath}/graph-new.pb 2>&1")
    new_variables_match = /Found \d+ variables:.+$/.match(new_summarize_graph_output)
    refute_nil new_variables_match, "Unexpected summarize_graph output for graph-new.pb (no found variables)"
    new_variables_names = new_variables_match[0].scan(/name=([^,]+)/).flatten.sort

    refute_equal variables_names, new_variables_names, "transform_graph didn't obfuscate variable names"

    benchmark_model_match = /benchmark_model -- (.+)$/.match(new_summarize_graph_output)
    refute_nil benchmark_model_match,
      "Unexpected summarize_graph output for graph-new.pb (no benchmark_model example)"

    benchmark_model_args = benchmark_model_match[1].split
    benchmark_model_args.delete("--show_flops")

    benchmark_model_command = [
      "#{bin}/benchmark_model",
      "--time_limit=10",
      "--num_threads=1",
      *benchmark_model_args,
      "2>&1",
    ].join(" ")

    assert_includes shell_output(benchmark_model_command),
      "Timings (microseconds):",
      "Unexpected benchmark_model output (no timings)"
  end
end
