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
    manifest_sha256 "21d1a02d6a034ce9bd936ff7c68c2756b7c208ef14350832463f54c9b6ec45b5"
    sha256 cellar: :any, arm64_golden_gate: "dbb82fe54e234cf6227fdfbedf43bd5ccf42bf1b1f73cd15ad78a5b5e6f506e1"
    sha256 cellar: :any, arm64_tahoe:       "5c9940493cd7ad0a9158fc2e965614c519b4bcf83ceac4fee0f3dc1a7df2a604"
    sha256 cellar: :any, arm64_sequoia:     "99b5a0d3be59fd3906e3e6acd23a70857f07b9b0c5fc84e2a94c1cf3429b3bdb"
    sha256 cellar: :any, arm64_linux:       "016af25122773825edd8b3d5e102d8c9acca06d07280929282012dbbd254913b"
    sha256 cellar: :any, x86_64_linux:      "4f6934df64d727960ea860e15145902bf563a8a9b83c476e4027655fc3d177ad"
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
