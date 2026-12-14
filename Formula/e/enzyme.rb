class Enzyme < Formula
  desc "High-performance automatic differentiation of LLVM"
  homepage "https://enzyme.mit.edu"
  url "https://github.com/EnzymeAD/Enzyme/archive/refs/tags/v0.0.315.tar.gz"
  sha256 "67cf6718939dab8aedffdd966f0d0c3db06e68403ea8f92fe34c58356a357892"
  license "Apache-2.0" => { with: "LLVM-exception" }
  head "https://github.com/EnzymeAD/Enzyme.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "d715ea38dabba18d1a280f78b906f9b3369ec3e7f2456e4b4bd4255316d4afbb"
    sha256 cellar: :any, arm64_golden_gate: "8fbb642de47c5b356eaa0b9ab566e93b2a01a8e96148c4fc27408067936ce5d2"
    sha256 cellar: :any, arm64_tahoe:       "63fe17b23616be8b6161a89559ea0d11ab5a3ac34e975a9a9c55d107c4dd47b3"
    sha256 cellar: :any, arm64_sequoia:     "cdcd96d22731f3115e5521e53d727ab11b4f25010ba315beffd5eb5288e03d49"
    sha256 cellar: :any, arm64_linux:       "e464fe727290b1547bd330b14a5511dfe1c291f07606b550a316d20df01018e2"
    sha256 cellar: :any, x86_64_linux:      "0c1b614b839022d79aedd5e5ce5cbcdbcbc44a28522fcd759dbb8674066d7ded"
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
