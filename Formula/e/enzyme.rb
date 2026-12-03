class Enzyme < Formula
  desc "High-performance automatic differentiation of LLVM"
  homepage "https://enzyme.mit.edu"
  url "https://github.com/EnzymeAD/Enzyme/archive/refs/tags/v0.0.312.tar.gz"
  sha256 "a7453c8f5312b2d661983983dc33f158242f3083e2cecbb8703000583b1d62a9"
  license "Apache-2.0" => { with: "LLVM-exception" }
  head "https://github.com/EnzymeAD/Enzyme.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "48039da997a036ec6f4518db0875c527663edcde2e6b18aea8e68b870824dda7"
    sha256 cellar: :any, arm64_golden_gate: "cbe71e9f3b6ca291f351f308daad323fc27db55a40d350acedd45e411e5ac307"
    sha256 cellar: :any, arm64_tahoe:       "df01591e4fac4ec8b91ff229aeb0449cdb0c54f13516eddc292db2102e45c32b"
    sha256 cellar: :any, arm64_sequoia:     "0d16286293c559df7eb2987154f43650f7ad415fb7f2a00798bc15e0611f20d5"
    sha256 cellar: :any, arm64_linux:       "50004c71a2f3aae6f74c208b910d7199e6312aea3802f7f13d985c62984392e8"
    sha256 cellar: :any, x86_64_linux:      "365441708c62d6188bb0dcf1e1bf644b283277946296c2f26da765c96a7b70c9"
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
