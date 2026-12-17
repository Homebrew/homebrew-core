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
    manifest_sha256 "2f08eca7ce195d13198e19ab94d9a063ca12820b8598a87561e73d3e8864844e"
    sha256 cellar: :any, arm64_golden_gate: "9d3d18883ea5bbf276a8a05b2b511a1e0ee0708b6d7e787099f24d09ad92511f"
    sha256 cellar: :any, arm64_tahoe:       "0b4bddadcf71f1f4cd94b36dfa61105f5453d07f235eaaa6333c4071547b359e"
    sha256 cellar: :any, arm64_sequoia:     "f92ccab5a54294edfc75d8cdb98e6cdb27c350161dfa79bd8a433d4db9f76c90"
    sha256 cellar: :any, arm64_linux:       "7147299eb8bd06ef794f9e11f0ff5f4615dfefb3b62a846111846d2fe80a120c"
    sha256 cellar: :any, x86_64_linux:      "012b3503120ddfa9fef7630c0ecc2898b4ef45c278e3da1c62e407b1eccfd156"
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
