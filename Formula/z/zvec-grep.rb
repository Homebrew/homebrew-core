class ZvecGrep < Formula
  desc "Agent-friendly hybrid workspace search across code and non-code content"
  homepage "https://github.com/zvec-ai/zvec-grep"
  url "https://github.com/zvec-ai/zvec-grep/archive/refs/tags/v0.3.1.tar.gz"
  sha256 "32c50fa2fb7113d522cfd2439c7004124d85061f849e4f20aa4ff5cd8026ee29"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "9eb4a723057ae07a61bfbfcf0008111b6b2d36dc56a6e28382c0d7b66a0011cd"
    sha256 cellar: :any, arm64_golden_gate: "fdf5450fd7e02f90312c70f6740e23c81cc04a1647391c9b137f7bb99300c80f"
    sha256 cellar: :any, arm64_tahoe:       "5bd5d4d2eb01c37f6fe3a44ed2e0526d98da280e746f29cd4f7000edd9bf93b4"
    sha256 cellar: :any, arm64_sequoia:     "4a6f39a575e979f40b9735e0fcceaef3fc0fe9cfa454db38895e4620616558d4"
    sha256 cellar: :any, arm64_linux:       "951d0c0a421e09a377148b84b99a07345aca65a04066d9a57a7afda0fde06688"
    sha256 cellar: :any, x86_64_linux:      "3c2b066dd8b1ede506f3477b1a9ee9b2a800ecfe27967ac021c5d814c2756b2a"
  end

  depends_on "boost" => :build
  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "onnxruntime"
  depends_on "re2"
  depends_on "thrift"

  on_linux do
    depends_on "llvm" => :build # libclang for bindgen
  end

  on_arm do
    depends_on "simde" => :build
  end

  # The C API build requires the submodules omitted from GitHub's source archives.
  resource "zvec" do
    url "https://github.com/alibaba/zvec.git",
        tag:      "v0.8.1",
        revision: "30d662db4d2467937d843443074b34743bcc9baa"
  end

  # llama-cpp-sys-2 verifies the source tree against its source-lock.json.
  resource "llama-cpp" do
    url "https://github.com/ggml-org/llama.cpp/archive/5f55650a78f92aff4d48d671423e888fac0469ff.tar.gz"
    sha256 "fbe057befdd49046adbbcd9f19ad34e04c981558744d55db18702f41d4d01b07"
  end

  allow_network_access! :build

  def install
    # llama.cpp's vendored subprocess.h selects APIs by deployment target.
    # Without this, CLT-only builders can default to the host macOS version.
    ENV["MACOSX_DEPLOYMENT_TARGET"] = MacOS.version.to_s if OS.mac?

    native_lib = libexec/"lib"
    zvec_version = resource("zvec").version
    resource("zvec").stage do
      if Hardware::CPU.arm?
        inreplace "thirdparty/FastPFOR/CMakeLists.txt", "FetchContent_MakeAvailable(simde)",
                  "set(simde_SOURCE_DIR #{formula_opt_include("simde")})"
      end

      # Arrow builds separately. Use Homebrew's Boost, Thrift and RE2 and
      # propagate the link dependencies of its static Parquet and compute libraries.
      inreplace "thirdparty/arrow/CMakeLists.txt" do |s|
        s.gsub! "-DARROW_DEPENDENCY_SOURCE=BUNDLED",
                "-DARROW_DEPENDENCY_SOURCE=BUNDLED -DBoost_SOURCE=SYSTEM -DThrift_SOURCE=SYSTEM -Dre2_SOURCE=SYSTEM"
        s.gsub! 'INTERFACE_LINK_LIBRARIES "Arrow::arrow_depends;Arrow::arrow_static"',
                'INTERFACE_LINK_LIBRARIES "Arrow::arrow_depends;Arrow::arrow_static;thrift;re2"'
      end

      args = %W[
        -DCMAKE_POLICY_VERSION_MINIMUM=3.5
        -DOVERRIDE_GIT_DESCRIBE=v#{zvec_version}
        -DBUILD_C_BINDINGS=ON
        -DBUILD_PYTHON_BINDINGS=OFF
        -DBUILD_TOOLS=OFF
      ]
      system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
      system "cmake", "--build", "build", "--target", "zvec_c_api"
      native_lib.install "build/lib/#{shared_library("libzvec_c_api")}"
    end

    resource("llama-cpp").stage buildpath/"llama-cpp"
    ENV["LLAMA_CPP_BUILD_MODE"] = "source"
    ENV["LLAMA_CPP_SOURCE_DIR"] = buildpath/"llama-cpp"
    ENV["ZVEC_AUTO_BUILD"] = "0"
    ENV["ZVEC_LIB_DIR"] = native_lib
    ENV["LIBCLANG_PATH"] = formula_opt_lib("llvm") if OS.linux?

    # Skip the runtime download and let zg find the shared library relative to its executable.
    ort = formula_opt_lib("onnxruntime")/shared_library("libonnxruntime", 1)
    ENV["ORT_DYLIB_PATH"] = ort
    native_lib.install_symlink ort
    cd "rust" do
      system "cargo", "install", *std_cargo_args(root: libexec, path: "crates/zg")
    end
    bin.install_symlink libexec/"bin/zg"
  end

  service do
    run [opt_bin/"zg", "--server", "run"]
    keep_alive true
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/zg --version")

    (testpath/"f.txt").write("hello unified search\n")
    assert_match "hello unified search", shell_output("#{bin}/zg --rg -F unified f.txt")
  end
end
