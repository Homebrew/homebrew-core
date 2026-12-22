class Symengine < Formula
  desc "Fast symbolic manipulation library written in C++"
  homepage "https://www.sympy.org/en/index.html"
  url "https://github.com/symengine/symengine/archive/refs/tags/v0.16.1.tar.gz"
  sha256 "3e7e04c0f919cb25562409618d6f8da1c7e3e5f0758e4c84a29ff0551b0da893"
  license "MIT"

  bottle do
    manifest_sha256 "fe3082523b0350c6fa74b9bb18639ad688757303adac3e606d46440d6b1becde"
    sha256 cellar: :any, arm64_golden_gate: "6e0903facd6dc7fe1a99f6163531b50baf2528fd81336ea0c2ecfdcb8c4bf34e"
    sha256 cellar: :any, arm64_tahoe:       "b29671b9eb008522fa03bbd8ccf63fd22e16e6c5528d2208b7f9d6a1b9382106"
    sha256 cellar: :any, arm64_sequoia:     "6f13fcc7c60625724a50eb1874f5c3350aa7e6e2f0fc760877f5b69330add1d6"
    sha256 cellar: :any, arm64_linux:       "eaa9903037e9da85d242ccb79822c4fa1679af9f1ce92e6e89b8f380bcdf2b8f"
    sha256 cellar: :any, x86_64_linux:      "b0361aed75aa00f0ff6870f6a2f30a4f1e6c8a36967fffaff2c92f984dad07d6"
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
