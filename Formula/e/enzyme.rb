class Enzyme < Formula
  desc "High-performance automatic differentiation of LLVM"
  homepage "https://enzyme.mit.edu"
  url "https://github.com/EnzymeAD/Enzyme/archive/refs/tags/v0.0.319.tar.gz"
  sha256 "4f63aedae0845713452a5794fd4ce0354ad88b1bf4190124fbd2e11572af0297"
  license "Apache-2.0" => { with: "LLVM-exception" }
  head "https://github.com/EnzymeAD/Enzyme.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "3a477d172915ec5560c486518331f8ca52e114f57c83a415992380df393026f6"
    sha256 cellar: :any, arm64_golden_gate: "1a409c79748bb034053188771882db21ccb85e1c462261d24be6ca0e53a3d539"
    sha256 cellar: :any, arm64_tahoe:       "5a116dd232b4ba5858116acb8c6b6167fdc8a5b39a97c6ccd3de12af3f043f1c"
    sha256 cellar: :any, arm64_sequoia:     "61dd89dbd28aaa1b21ce8b5fc507639dac423b847e57674f666061576736f865"
    sha256 cellar: :any, arm64_linux:       "3a90d008fc94b407723354e817dca2a0aa5db57bc8b8934184d070b73ea84156"
    sha256 cellar: :any, x86_64_linux:      "839ff7f6f82c557a40e4cfc293d3cb6c4f6eb10fb3a552d37b4a48ded80f9b75"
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
