class Esbmc < Formula
  desc "Efficient SMT-based context-bounded model checker for C, C++, and Python"
  homepage "https://esbmc.github.io/"
  url "https://github.com/esbmc/esbmc/archive/refs/tags/v9.0.1.tar.gz"
  sha256 "c74313650e5a7c127900b4bed7cd6f9de3f1a5370016f0beed2deab3037d73bd"
  license "Apache-2.0"
  head "https://github.com/esbmc/esbmc.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "7cafc2d01f268ab0410c91c32beffc73bcbd7f57ccd991f7e8c22dd75b5ca18e"
    sha256 cellar: :any, arm64_golden_gate: "37fb6efa1675ac3555ffdc932b46e5930161b0da2b0d0509d1e78cf754a90d8f"
    sha256 cellar: :any, arm64_tahoe:       "7b7d928e6a3b27dd7f85089d9a55a1a46471184062a0396c55125577b62233c9"
    sha256 cellar: :any, arm64_sequoia:     "55810fd998298f9070f5f28bd78f24b77797e70dcf12ca4b5e94a7478a687f1d"
    sha256 cellar: :any, arm64_linux:       "c57ea4fb729acd93230570094fc3f1c7079fce6b86d73379859e1cfe9c1f3252"
    sha256 cellar: :any, x86_64_linux:      "2624cda3706403ceb43394f08e04cf19e25af265254becea041952cfc1125562"
  end

  depends_on "bison" => :build # macOS ships 2.3; esbmc requires >= 2.6.1
  depends_on "cmake" => :build
  depends_on "immer" => :build
  depends_on "nlohmann-json" => :build
  depends_on "pkgconf" => :build
  depends_on "bitwuzla"
  depends_on "boost"
  depends_on "fmt"
  depends_on "gmp"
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
