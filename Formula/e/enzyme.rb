class Enzyme < Formula
  desc "High-performance automatic differentiation of LLVM"
  homepage "https://enzyme.mit.edu"
  url "https://github.com/EnzymeAD/Enzyme/archive/refs/tags/v0.0.314.tar.gz"
  sha256 "f3ad84b497fb14237efd787cc718bff4fa796fccfe61cd9b03308e48425dff18"
  license "Apache-2.0" => { with: "LLVM-exception" }
  head "https://github.com/EnzymeAD/Enzyme.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "c41ac8b5fae9f6bd1bdcf3370871572a469e74f30b4c3b3d13d0c03e68f58a68"
    sha256 cellar: :any, arm64_golden_gate: "e17df39553fdc20cc5c23b6e5a2fe2b1c3929db797edaf5144b461c4e99625ed"
    sha256 cellar: :any, arm64_tahoe:       "3b4fa30be39c1e95e61414b3ba374837be2835082ada205971bc93a04901711f"
    sha256 cellar: :any, arm64_sequoia:     "9f953101ba9ed1bb3beab77d2dd4cf9b11be22097a00a433124f24c092206297"
    sha256 cellar: :any, arm64_linux:       "6d9f23fc98c5c49075d8459ff9ab7d19c471b12ae5772992fa8c8dc6c55ce865"
    sha256 cellar: :any, x86_64_linux:      "d3f907052ccf85b9a7837153ad064a80f46850457ad6e52b1be7b187b093950b"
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
