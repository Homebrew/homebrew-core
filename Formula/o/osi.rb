class Osi < Formula
  desc "Open Solver Interface"
  homepage "https://github.com/coin-or/Osi"
  url "https://github.com/coin-or/Osi/archive/refs/tags/releases/0.108.13.tar.gz"
  sha256 "1c50b4693ca1eeb0f377770f81ea30d587a909f5a295da6782b60f5ecaee5b8d"
  license "EPL-2.0"
  compatibility_version 1

  livecheck do
    url :stable
    regex(%r{^releases/v?(\d+(?:\.\d+)+)$}i)
  end

  bottle do
    manifest_sha256 "7fffb45a6630309c7fc51314aef81d7a42fceecc43162236179b408827302fb7"
    sha256 cellar: :any, arm64_golden_gate: "c693963183db8c3245ddfbfdbaf98875095cfde99bb38c0c12f1721d60861105"
    sha256 cellar: :any, arm64_tahoe:       "e3af1f60d38a2a5042c9c0045bde0799043c7b8c63de61595f3e4430a7e06479"
    sha256 cellar: :any, arm64_sequoia:     "481ef36afab724e250830458b96d728ba64e78873acc7bf9e3e9c810957463d4"
    sha256 cellar: :any, arm64_linux:       "8a03dde34b77b5e98bc82057d652e3fbbdc1c9956381a0909c051f5c2708d4ed"
    sha256 cellar: :any, x86_64_linux:      "7d3de80d9e8ccdd6a3b87184f94eb1492cfd09e1c299f686cd9c6f24e6b9ccfe"
  end

  depends_on "pkgconf" => :build
  depends_on "coinutils"

  on_macos do
    depends_on "openblas"
  end

  deny_network_access!

  def install
    # Work around - same as clp formula
    # Error 1: "mkdir: #{include}/osi/coin: File exists."
    mkdir include/"osi/coin"

    system "./configure", "--disable-silent-rules", "--includedir=#{include}/osi", *std_configure_args
    system "make", "install"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <OsiSolverInterface.hpp>

      int main() {
        OsiSolverInterface *si;
      }
    CPP
    system ENV.cxx, "-std=c++11", "test.cpp", "-L#{lib}", "-lOsi",
                    "-I#{include}/osi/coin",
                    "-I#{formula_opt_include("coinutils")}/coinutils/coin",
                    "-o", "test"
    system "./test"
  end
end
