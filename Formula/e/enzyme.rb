class Enzyme < Formula
  desc "High-performance automatic differentiation of LLVM"
  homepage "https://enzyme.mit.edu", browsed: "2026-12-19"
  url "https://github.com/EnzymeAD/Enzyme/archive/refs/tags/v0.0.326.tar.gz"
  sha256 "701ccf25a90eb8dce239d0cccfd9844d54f9507f0bf25d29ae8c4090601cd042"
  license "Apache-2.0" => { with: "LLVM-exception" }
  head "https://github.com/EnzymeAD/Enzyme.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "d917a9892203fdb9780f6afe68bfc6447ac2254415b5e0ba01dce5d9c3bc1098"
    sha256 cellar: :any, arm64_golden_gate: "246582b4654d73f25e9a093a68eb6257905a88a264fecc92e0497825913290cc"
    sha256 cellar: :any, arm64_tahoe:       "671399a7ccca6f4f4002b826b1bc8fc1247b841062e0bce1607d7a85bed94092"
    sha256 cellar: :any, arm64_sequoia:     "e3198d563b5d7754a1bcaabe7b1f039b646e5dc94cc2799e5b44dd1dde35b56c"
    sha256 cellar: :any, arm64_linux:       "81956f33bd4a492f9e829de4cc24f1b255f575bf31f72b71a23a60c810bc83f8"
    sha256 cellar: :any, x86_64_linux:      "03f33ff82125b85098d7df3f8547b1f7e21128056b1af7d8729fba82d10c1b68"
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
