class Enzyme < Formula
  desc "High-performance automatic differentiation of LLVM"
  homepage "https://enzyme.mit.edu", browsed: "2026-12-19"
  url "https://github.com/EnzymeAD/Enzyme/archive/refs/tags/v0.0.321.tar.gz"
  sha256 "db600bc2aab9c85fdc84876ad3e383a3023f281b6798fc60d2110920d9258069"
  license "Apache-2.0" => { with: "LLVM-exception" }
  head "https://github.com/EnzymeAD/Enzyme.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "91d60ded8b9d6c9bac4fd9869781d72a4b4c8ef89b5bbd1cf1f04215e167e6bf"
    sha256 cellar: :any, arm64_golden_gate: "baa7a74fc2438fb92373014afa37ea7726962add3d2e5cd42bf5c22bb450f657"
    sha256 cellar: :any, arm64_tahoe:       "0ab6774a02d7ae79c6ccc885d8233df401937560225cf84e3c18b7fd093a6775"
    sha256 cellar: :any, arm64_sequoia:     "bf23a639463da33f25e195b5e9acaa10f80d0061a8a6c6411d44639eb9045080"
    sha256 cellar: :any, arm64_linux:       "65e69ca304e8682e9ae1d659605c0e203c3bc6f2d64766dbc3fdaf47f20fdf51"
    sha256 cellar: :any, x86_64_linux:      "8b479774d2389a02b10f78d3027afd6e09f5fb4bcd4de366f3af5eba6ecf3d93"
  end

  depends_on "cmake" => :build
  depends_on "llvm"

  def llvm
    dep("llvm").to_formula
  end

  deny_network_access!

  def install
    system "cmake", "-S", "enzyme", "-B", "build", "-DLLVM_DIR=#{llvm.opt_lib}/cmake/llvm", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <stdio.h>
      extern double __enzyme_autodiff(void*, double);
      double square(double x) {
        return x * x;
      }
      double dsquare(double x) {
        return __enzyme_autodiff(square, x);
      }
      int main() {
        double i = 21.0;
        printf("square(%.0f)=%.0f, dsquare(%.0f)=%.0f", i, square(i), i, dsquare(i));
      }
    C

    ENV["CC"] = llvm.opt_bin/"clang"

    plugin = lib/shared_library("ClangEnzyme-#{llvm.version.major}")
    system ENV.cc, "test.c", "-fplugin=#{plugin}", "-O1", "-o", "test"
    assert_equal "square(21)=441, dsquare(21)=42", shell_output("./test")
  end
end
