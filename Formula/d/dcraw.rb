class Dcraw < Formula
  desc "Digital camera RAW photo decoding software"
  homepage "https://dechifro.org/dcraw/"
  url "https://dechifro.org/dcraw/archive/dcraw-9.28.0.tar.gz"
  mirror "https://mirrorservice.org/sites/distfiles.macports.org/dcraw/dcraw-9.28.0.tar.gz"
  sha256 "2890c3da2642cd44c5f3bfed2c9b2c1db83da5cec09cc17e0fa72e17541fb4b9"
  license "GPL-2.0-or-later"
  revision 4

  livecheck do
    url "https://distfiles.macports.org/dcraw/"
    regex(/href=.*?dcraw[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "96d6e05601e64d6a2b879cd1be95436e979c73f19adc6dcc4af2a4bcba607679"
    sha256 cellar: :any, arm64_golden_gate: "ed10405985d97419ad2d3c1b98148a835bc24b7113273f60a377ee1acc53682a"
    sha256 cellar: :any, arm64_tahoe:       "3c64086f1b8b997a6bbc097be01bb446ef882139e72ece08259ce454bd8b2176"
    sha256 cellar: :any, arm64_sequoia:     "00943f40b54abdea5cce7c5322a29bce1be8994100ef879464201cbaa0ca4451"
    sha256 cellar: :any, arm64_linux:       "8f9fd5e11c0cedf22d20b300d0ed426d24f59e227925f11246d2d3d646f95bc8"
    sha256 cellar: :any, x86_64_linux:      "5b0b5d42e87e15d15b62503988f7f300063a7194463905f4fe7e8c16a2163f43"
  end

  depends_on "jasper"
  depends_on "jpeg-turbo"
  depends_on "little-cms2"

  deny_network_access!

  def install
    ENV.append "LDLIBS", "-lm -ljpeg -llcms2 -ljasper"
    system "make", "dcraw"
    bin.install "dcraw"
    man1.install "dcraw.1"
  end

  test do
    assert_match "\"dcraw\" v9", shell_output(bin/"dcraw", 1)
  end
end
