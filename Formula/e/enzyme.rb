class Enzyme < Formula
  desc "High-performance automatic differentiation of LLVM"
  homepage "https://enzyme.mit.edu"
  url "https://github.com/EnzymeAD/Enzyme/archive/refs/tags/v0.0.313.tar.gz"
  sha256 "e08602654bb08701b5a0c81c6da1640bfcb1e6035256bd808aa9ac6bbf281dea"
  license "Apache-2.0" => { with: "LLVM-exception" }
  head "https://github.com/EnzymeAD/Enzyme.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "5d4ba617d3b52bb5093f88f868e5535c979a1c259b484346bf44bc353410e16d"
    sha256 cellar: :any, arm64_golden_gate: "2f29b655573e1c882869b2d36946c3c8b3c8baedf5aabe6be7f7da48b41f6d90"
    sha256 cellar: :any, arm64_tahoe:       "60a3aa763330a507225bc35c7a1f174e00abed43265e3a89e47f1218040b074d"
    sha256 cellar: :any, arm64_sequoia:     "c46a96a9b5441b81de3286efa23ba1cc5f1468bd9ca3f35b2d2310342b911bc5"
    sha256 cellar: :any, arm64_linux:       "10e02cf4ae93e6b636e9dbceb4bfbd12a4f0c27f2262f2dedaaa903e6efc9b7d"
    sha256 cellar: :any, x86_64_linux:      "b6715fb7b35a0b06599780903654e6e3fcb13b761f6970c092ab2dbdd1807f8d"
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
