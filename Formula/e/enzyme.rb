class Enzyme < Formula
  desc "High-performance automatic differentiation of LLVM"
  homepage "https://enzyme.mit.edu"
  url "https://github.com/EnzymeAD/Enzyme/archive/refs/tags/v0.0.316.tar.gz"
  sha256 "6dcedb71f6e61b131ad234162ed9cfc12fd13c36dde1d0a987e7e2d99529d3c1"
  license "Apache-2.0" => { with: "LLVM-exception" }
  head "https://github.com/EnzymeAD/Enzyme.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "b5a104eac2f781d22561ed6b62afca4e3c1f7e1abd48178d7e8142258513f168"
    sha256 cellar: :any, arm64_golden_gate: "860274db06609fee5aef95daf44509cb1328bd5c9dc229164c1c0e7c23951f5c"
    sha256 cellar: :any, arm64_tahoe:       "d9e2dd8a3f035b616e7888c1021e137a58360e21fd51ce85b1615fc75339d6ba"
    sha256 cellar: :any, arm64_sequoia:     "cb877bb9781a6c097b8c9868a9edb62fb2fcf5be472209bc11d4e9fcdafb670a"
    sha256 cellar: :any, arm64_linux:       "c10dd481b4d52fd7b85da7a4c6e53b2f19440408439028a3c3e354bc8f4a5934"
    sha256 cellar: :any, x86_64_linux:      "4d8382eb9ed5f48bffbb4d1a2b53c30c44fee935a76803989ffedab962fb2c0f"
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
