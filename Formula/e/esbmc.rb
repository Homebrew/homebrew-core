class Esbmc < Formula
  desc "Efficient SMT-based context-bounded model checker for C, C++, and Python"
  homepage "https://esbmc.github.io/"
  url "https://github.com/esbmc/esbmc/archive/refs/tags/v9.0.4.tar.gz"
  sha256 "9056b6da9ca019822aaf843af5ddbecfb0ad66201128006d475f7a49024c04ae"
  license "Apache-2.0"
  head "https://github.com/esbmc/esbmc.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "b40a998fe2a2fc9b04efd4c3cf4fa8bf8e8659f25e5197ff1d9db53ab4727c96"
    sha256 cellar: :any, arm64_golden_gate: "087d8bd5caced3e2f6768593c5a09239b67e7195cefa9601f46cac1ada34175a"
    sha256 cellar: :any, arm64_tahoe:       "0de318317153956286129bbf343640cc4a06e643bf1b815a78061dc320bc11fe"
    sha256 cellar: :any, arm64_sequoia:     "f651ee416d339c79888dab21e825543157054921c7545c51cf7e2ad2d6a8d707"
    sha256 cellar: :any, arm64_linux:       "79226b6f0526ac5ea05d7b98022c68cc389edd38d1c45d1a377828ee28464501"
    sha256 cellar: :any, x86_64_linux:      "f89127ab16c6a4c6a85d1cf1cf73ebf83e62e489c3206de706439ef925a4d94a"
  end

  depends_on "bison" => :build # macOS ships 2.3; esbmc requires >= 2.6.1
  depends_on "cmake" => :build
  depends_on "immer" => :build
  depends_on "nlohmann-json" => :build
  depends_on "pkgconf" => :build
  depends_on "bitwuzla"
  depends_on "boost"
  depends_on "fmt"
  depends_on "llvm@22"
  depends_on "python@3.15"
  depends_on "yaml-cpp"
  depends_on "z3"

  uses_from_macos "flex" => :build

  on_macos do
    depends_on "llvm" => :build if DevelopmentTools.clang_build_version <= 1699
  end

  fails_with :clang do
    build 1699
    cause "need C++20 floating point atomic (P0020r6)"
  end

  deny_network_access!

  def install
    # Boolector's CMake downloads CPM.cmake even when Boolector is disabled
    inreplace "src/solvers/boolector/CMakeLists.txt", "include(CPM)\n", ""

    llvm_lib = dep("llvm").opt_lib
    args = %W[
      -DLLVM_DIR=#{llvm_lib}/cmake/llvm
      -DClang_DIR=#{llvm_lib}/cmake/clang
      -DPython3_EXECUTABLE=#{python3}
      -DBitwuzla_DIR=#{formula_opt_prefix("bitwuzla")}
      -DENABLE_PYTHON_FRONTEND=ON
      -DENABLE_FUZZER=OFF
      -DENABLE_Z3=ON
      -DZ3_DIR=#{formula_opt_lib("z3")}/cmake/z3
      -DENABLE_BOOLECTOR=OFF
      -DENABLE_BITWUZLA=ON
      -DENABLE_GOTO_CONTRACTOR=OFF
      -DBUILD_STATIC=OFF
    ]
    args << "-DC2GOTO_SYSROOT=#{MacOS.sdk_path}" if OS.mac?
    args << "-DENABLE_BUNDLE_LIBC_32BIT=OFF" if OS.linux?
    # Reduce overlinking to gmp, xz and zstd
    args << "-DCMAKE_EXE_LINKER_FLAGS=-Wl,-dead_strip_dylibs" if OS.mac?

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
    python_libexec = dep("python").opt_libexec
    bin.env_script_all_files libexec/"bin", PATH: "#{python_libexec}/bin:$PATH"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <assert.h>
      int main() {
        int x = 5;
        assert(x == 5);
        return 0;
      }
    C
    output = shell_output("#{bin}/esbmc #{testpath}/test.c --no-bounds-check --no-pointer-check 2>&1")
    assert_match "VERIFICATION SUCCESSFUL", output

    (testpath/"test.py").write <<~PYTHON
      value = 5
      assert value != 5
    PYTHON
    output = shell_output("#{bin}/esbmc #{testpath}/test.py 2>&1", 1)
    assert_match "VERIFICATION FAILED", output
  end
end
