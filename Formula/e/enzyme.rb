class Enzyme < Formula
  desc "High-performance automatic differentiation of LLVM"
  homepage "https://enzyme.mit.edu", browsed: "2026-12-19"
  url "https://github.com/EnzymeAD/Enzyme/archive/refs/tags/v0.0.320.tar.gz"
  sha256 "eb7f416d80963fce84af9c06118ec04d1eb69a7c758fb4b2df3c6070a09f7ba6"
  license "Apache-2.0" => { with: "LLVM-exception" }
  head "https://github.com/EnzymeAD/Enzyme.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "17b0ea6c253699fb574d89dea211a3ca10fc1489822e95963447dc7c2fa09b8b"
    sha256 cellar: :any, arm64_golden_gate: "ff0228e72bfd46db96fc13ec5c0be3eaa9d373c7d6663e8f78d30b25bd28a8b1"
    sha256 cellar: :any, arm64_tahoe:       "2b8a71328294694d881745659c10f9d2ac3e671f2a3f772deb8223a9794153b3"
    sha256 cellar: :any, arm64_sequoia:     "c7ea3fb22b0662909e00796129cd2e29d474ced6dc73907817be172319ba3488"
    sha256 cellar: :any, arm64_linux:       "7ee8a6c875a60292638d8fd6231e4a72dd8d52fe2f4f346968bce6a60f628cb7"
    sha256 cellar: :any, x86_64_linux:      "72d27fd3065a2d4a802e3be5d643f70bd998c9e75b76c5bfa09958431eb0b297"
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
