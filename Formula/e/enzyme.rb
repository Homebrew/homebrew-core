class Enzyme < Formula
  desc "High-performance automatic differentiation of LLVM"
  homepage "https://enzyme.mit.edu"
  url "https://github.com/EnzymeAD/Enzyme/archive/refs/tags/v0.0.318.tar.gz"
  sha256 "168da68003c0b256e11a9a8eed71a8bf94a1bb2e786e45436cac6480bfda4248"
  license "Apache-2.0" => { with: "LLVM-exception" }
  head "https://github.com/EnzymeAD/Enzyme.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "3df23eb2a0b44ef3ced48807540efe94ef971480d06419c6230b11c5a7e0823f"
    sha256 cellar: :any, arm64_golden_gate: "0525e554fd4bd570952a459202245a54e4b96acc5c0273452a0ec98800a6b5fb"
    sha256 cellar: :any, arm64_tahoe:       "1b7928cbd6a0fd5b792fe651b8a71777527b7e71256138c7e2d8b298bc437cbe"
    sha256 cellar: :any, arm64_sequoia:     "19877f287b110de037ed1406db2aff3763a12b5903e73e74543966ccf9976830"
    sha256 cellar: :any, arm64_linux:       "b3dbfdf16d0351689ba42d1e71df155c5a65bff9eb4d147d8650f6154f4194ab"
    sha256 cellar: :any, x86_64_linux:      "0072b83ccca18cfbe198d814ef501c2e29170e13c4315ac4872f24f632f54836"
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
