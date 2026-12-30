class Enzyme < Formula
  desc "High-performance automatic differentiation of LLVM"
  homepage "https://enzyme.mit.edu", browsed: "2026-12-19"
  url "https://github.com/EnzymeAD/Enzyme/archive/refs/tags/v0.0.324.tar.gz"
  sha256 "736833c3731fa147758524f02b3ddaa0b4cd6bd30bedd144f85873da9a2d32d7"
  license "Apache-2.0" => { with: "LLVM-exception" }
  head "https://github.com/EnzymeAD/Enzyme.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "cd22e63924ddf8d01982cf9e4844e30dcb7ca6838ef9b06819eb3377318cfb50"
    sha256 cellar: :any, arm64_golden_gate: "bc06c6a3a65182850355abb5b862b0ad3d104c54a82cda662c50fbec9ec278b4"
    sha256 cellar: :any, arm64_tahoe:       "f11fbb5d467d83ac60fd9ce104d27e0333f565d0c0d6e6d204bc6ae9caa67936"
    sha256 cellar: :any, arm64_sequoia:     "5cbf16120cda2f33da265e200cec98767f6be7d04b58290b14eca71fa9481ff8"
    sha256 cellar: :any, arm64_linux:       "d6a2ea0711b11db41c676cd413caa8529c6f04f720cb2496efc57f2ba6a2ec2e"
    sha256 cellar: :any, x86_64_linux:      "473917952218e8291994758d99f466387031349e16e1a4a9398120f09f407f80"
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
