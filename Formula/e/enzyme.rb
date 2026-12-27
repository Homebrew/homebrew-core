class Enzyme < Formula
  desc "High-performance automatic differentiation of LLVM"
  homepage "https://enzyme.mit.edu", browsed: "2026-12-19"
  url "https://github.com/EnzymeAD/Enzyme/archive/refs/tags/v0.0.323.tar.gz"
  sha256 "27f74325fead616b15fce2c390570338d0cbef55c4ba936f6b0302dd1fd43bc4"
  license "Apache-2.0" => { with: "LLVM-exception" }
  head "https://github.com/EnzymeAD/Enzyme.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "1bddd596305b24ed86aebb6a9e49b04f9f101ff438b2965b67ada05724540d2f"
    sha256 cellar: :any, arm64_golden_gate: "701036c354d08e86c37914e2a4b7f2dbe71f196f390ca2c06db8ca9bc413a0a6"
    sha256 cellar: :any, arm64_tahoe:       "73f632e29e47f5b58a3d37a847fbe0fb85d648452b1803b289cc7a09aff58fdd"
    sha256 cellar: :any, arm64_sequoia:     "8d4ab62501e5213211a16618245b78ae6059494c8fbadc65d9d8c6547edc9cc0"
    sha256 cellar: :any, arm64_linux:       "ff922af49234494775fd3b535cb7211a17ba0fc012cd39ba196ccebc5dc2ab2c"
    sha256 cellar: :any, x86_64_linux:      "4413a13505bfeb1834779c8528e07580fee65923c60ab5f74c75cc65ea23b743"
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
