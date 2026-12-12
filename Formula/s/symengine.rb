class Symengine < Formula
  desc "Fast symbolic manipulation library written in C++"
  homepage "https://www.sympy.org/en/index.html"
  url "https://github.com/symengine/symengine/archive/refs/tags/v0.16.0.tar.gz"
  sha256 "83a76f0acae37d24854b402699c62cc68135df822cf9bdeef3482a39546ba618"
  license "MIT"

  bottle do
    manifest_sha256 "29634608e39428c33b810ebb1aa84b25a583ee1205961eb8d2f25588d6fd964b"
    sha256 cellar: :any, arm64_golden_gate: "259a719f8b850cf9c62338ea575e6d6465faf8093c5cf9290e0a9c48f3b2c78c"
    sha256 cellar: :any, arm64_tahoe:       "43491d12138e0c4a45c500d4cdff71bf271d10d553112cbdf6351e795acea97f"
    sha256 cellar: :any, arm64_sequoia:     "8f9ca27f820b5ce6115f8abd32a94e0bbb875346741f8e042d7dda77b3d7c5ca"
    sha256 cellar: :any, arm64_linux:       "33385a81a2f12b2b8708e0f520d61f81cd1b2cfe7a1c8b66f9763b8648f7b15f"
    sha256 cellar: :any, x86_64_linux:      "4cfa26dcf5a7e371d443240bf031802f0cd4e323bd516afae4cfe1444c93fb6f"
  end

  depends_on "cereal" => :build
  depends_on "cmake" => :build
  depends_on "flint"
  depends_on "gmp"
  depends_on "libmpc"
  depends_on "llvm"
  depends_on "mpfr"

  deny_network_access!

  def install
    llvm_lib = dep("llvm").opt_lib
    system "cmake", "-S", ".", "-B", "build",
                    "-DBUILD_SHARED_LIBS=ON",
                    "-DWITH_MPFR=ON",
                    "-DWITH_MPC=ON",
                    "-DINTEGER_CLASS=flint",
                    "-DWITH_LLVM=ON",
                    "-DCMAKE_UNITY_BUILD=ON",
                    "-DLLVM_DIR=#{llvm_lib}/cmake/llvm",
                    "-DWITH_SYMENGINE_THREAD_SAFE=ON",
                    "-DWITH_SYSTEM_CEREAL=ON",
                    *std_cmake_args

    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <symengine/expression.h>
      using SymEngine::Expression;
      int main() {
        auto x=Expression('x');
        auto ex = x+sqrt(Expression(2))+1;
        auto equality = eq(ex+1, expand(ex));
        return equality == true;
      }
    CPP
    lib_flags = [
      "-L#{formula_opt_lib("gmp")}", "-lgmp",
      "-L#{formula_opt_lib("mpfr")}", "-lmpfr",
      "-L#{formula_opt_lib("flint")}", "-lflint"
    ]
    system ENV.cxx, "test.cpp", "-std=c++11", "-L#{lib}", "-lsymengine", *lib_flags, "-o", "test"

    system "./test"
  end
end
