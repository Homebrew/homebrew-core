class Enzyme < Formula
  desc "High-performance automatic differentiation of LLVM"
  homepage "https://enzyme.mit.edu", browsed: "2026-12-19"
  url "https://github.com/EnzymeAD/Enzyme/archive/refs/tags/v0.0.325.tar.gz"
  sha256 "91365cb9aa908379a9e87763a4581c6d99f160a92a4aaa685ba4f8b6f8cf3a65"
  license "Apache-2.0" => { with: "LLVM-exception" }
  head "https://github.com/EnzymeAD/Enzyme.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "0f0bf2791fbfe57690976782e93663f7316656f9a69e1681e6acb9c004e07dd1"
    sha256 cellar: :any, arm64_golden_gate: "b3fdf4235203426e4c61e94c19cacb1e0e08c020a7dcbab83a3612fbb8db4fe2"
    sha256 cellar: :any, arm64_tahoe:       "4d53806d75d4089cb1ee9e767975ac099840e442da6e5dde75ef93c51ca504e9"
    sha256 cellar: :any, arm64_sequoia:     "e35cecc2155da15678bef8ae6fcf95143194ee0f593dd251855ed8e97bb3533f"
    sha256 cellar: :any, arm64_linux:       "9dda2e75523f89cd44e04e7bfbfd5cebd8df0187ab49e7ac73c88c61e5b378ef"
    sha256 cellar: :any, x86_64_linux:      "7b0868298b04cf833baf33587a3da501c2b73bf0d3d5f2d2411c0fb47f8ea7e5"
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
