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
    manifest_sha256 "67ba5a2ec1a834385d743999d4eddf404554681b186f02f4592b48c4b79ac6e9"
    sha256 cellar: :any, arm64_golden_gate: "bb64eb5494c27597221f86c97e23a856ecb4ca726b2a6672d99f797b87efe735"
    sha256 cellar: :any, arm64_tahoe:       "94fcd8b7d3616db5d3167a7e1413f6a429493ffe8b940108c14f5357be33f710"
    sha256 cellar: :any, arm64_sequoia:     "1c54fc08e0407e9180acf0047df7e80262562941617401b16f01df58a517dfa3"
    sha256 cellar: :any, arm64_linux:       "20f6dc688dec2607e2689df9240996ab2ae38ec177d5c516f605304b156400f2"
    sha256 cellar: :any, x86_64_linux:      "1f219f5b5ac0174daac65002ea1b44e96494b73a8b345f6e1915030a1f8c90c8"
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
