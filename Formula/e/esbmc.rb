class Esbmc < Formula
  desc "Efficient SMT-based context-bounded model checker for C, C++, and Python"
  homepage "https://esbmc.github.io/"
  url "https://github.com/esbmc/esbmc/archive/refs/tags/v9.0.2.tar.gz"
  sha256 "4db1da6839c1c5cfab132b83694533fe34e0882b4afd329de614dddce55ab0e8"
  license "Apache-2.0"
  revision 1
  head "https://github.com/esbmc/esbmc.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "a7f273a872309227686b9289c1083f916aa8bc5ffebd1903cac933845ea83017"
    sha256 cellar: :any, arm64_golden_gate: "974172350fb2185e148f202f6b4336c7177a5e70ec63df1cfd05152e38e7bc2d"
    sha256 cellar: :any, arm64_tahoe:       "93f940b5d2808d074f4524ea350c8e0dffdde3f447d402438dbeb5ee91e5d973"
    sha256 cellar: :any, arm64_sequoia:     "40a7afb0c1e893efac6d89a3e39e093385be1420904e6e5dfb532c95cba0d639"
    sha256 cellar: :any, arm64_linux:       "1807e6d1bb51e83111b043f5b161ed4edd6babd2e505f7844c9fcda53cc0487f"
    sha256 cellar: :any, x86_64_linux:      "26681de896cbc234679871368d3c60ff6d33ad53f59cd399a24fb9c498f7b63c"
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
