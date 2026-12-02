class LiquidDsp < Formula
  desc "Digital signal processing library for software-defined radios"
  homepage "https://liquidsdr.org/"
  url "https://github.com/jgaeddert/liquid-dsp/archive/refs/tags/v1.8.4.tar.gz"
  sha256 "c1c790b410df539464d99786b1e7af5fcab1376da0bd8d4763a971528ebcd35c"
  license "MIT"
  compatibility_version 1

  bottle do
    manifest_sha256 "6d90ce7484ad8e3ebe37d6831890a634582f07b0fa98cc14ca9e3a8ebce06356"
    sha256 cellar: :any, arm64_golden_gate: "86da2c2f7d475c7500f79b549747e2fc2c55034966db5405fdc41310cb2cf0d8"
    sha256 cellar: :any, arm64_tahoe:       "286acb3a3084f90a8e19f2114840590ae382fa58c7e16cad497dbadaa88316d3"
    sha256 cellar: :any, arm64_sequoia:     "e73b817c3d39b93782c7696f5ddc9bb0ab65ee22c5cba1c821f02ab9b6617b38"
    sha256 cellar: :any, arm64_linux:       "c0b7e3957f417b435ac8e90f18f270e717a08faeedb449762b7b3e7ada576f60"
    sha256 cellar: :any, x86_64_linux:      "712c667c40da7aa5347447b7537026696612c30d637186f56ed2ebcb077e7142"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "fftw"

  deny_network_access!

  def install
    system "./bootstrap.sh"
    system "./configure", "--prefix=#{prefix}"
    system "make", "install"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <liquid/liquid.h>
      int main() {
        if (!liquid_is_prime(3))
          return 1;
        return 0;
      }
    C
    system ENV.cc, "test.c", "-o", "test", "-L#{lib}", "-lliquid"
    system "./test"
  end
end
