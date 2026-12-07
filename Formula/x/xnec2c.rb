class Xnec2c < Formula
  desc "Multi-threaded EM tool based on NEC2 to model antenna radiation patterns"
  homepage "https://www.xnec2c.org/"
  url "https://www.xnec2c.org/releases/xnec2c-v4.4.18.tar.gz"
  sha256 "0e1b05dddee94854c32955b8189a7f0a9e0281c7f5888dc96c1a154a882f1116"
  license "GPL-3.0-or-later"

  livecheck do
    url "https://www.xnec2c.org/releases/"
    regex(/href=.*?xnec2c[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "af3a49abecff9471963427c7189f16f45ad34e269833378e906a08c267c9774d"
    sha256 cellar: :any, arm64_golden_gate: "3c7b12ea0f8d3a4717d51c2746d00c48df99af62fbd95eed209956d5a5037342"
    sha256 cellar: :any, arm64_tahoe:       "0f96dceaa1fac88f5ce825f668d978aa5f1618ea41e89744a7881cc78da4f902"
    sha256 cellar: :any, arm64_sequoia:     "337e34159f1ad6b9ec9063443e9e26cc20dba7dd5ce3c4fb3272fb0e3d0e87e1"
    sha256 cellar: :any, arm64_linux:       "bd605b239e870856dbee19a2544835450857e1b14fad9954b8f491bcda10c63b"
    sha256 cellar: :any, x86_64_linux:      "4b1b49aca7102316c66446366700bbe96cdde5bcc85273291d548e3efb6cdb2c"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "gettext" => :build
  depends_on "libtool" => :build
  depends_on "pkgconf" => :build

  depends_on "cairo"
  depends_on "gdk-pixbuf"
  depends_on "glib"
  depends_on "gsl"
  depends_on "gtk+3"
  depends_on "pango"

  on_macos do
    depends_on "at-spi2-core"
    depends_on "gettext"
    depends_on "harfbuzz"
  end

  on_linux do
    depends_on "xorg-server" => :test
  end

  deny_network_access!

  def install
    system "autoreconf", "--force", "--install", "--verbose"
    system "./configure", *std_configure_args
    system "make", "install"
  end

  test do
    (testpath/"dipole.nec").write <<~EOF
      CM Half-wave dipole for 146 MHz (2m band) in free space
      CE
      GW 1 21 0.0 -0.485 0.0 0.0 0.485 0.0 0.001
      GE 0
      EX 0 1 11 0 1.0 0.0
      FR 0 21 0 0 140.0 0.6
      RP 0 37 73 1000 0.0 0.0 5.0 5.0
      EN
    EOF

    cmd = "#{bin}/xnec2c -i dipole.nec --write-csv dipole.csv -b"
    cmd = "#{formula_opt_bin("xorg-server")}/xvfb-run #{cmd}" if OS.linux? && ENV.exclude?("DISPLAY")
    system cmd
    csv = (testpath/"dipole.csv").readlines
    assert_match(/^mhz,zreal,zimag/, csv.first)
    assert_equal 21, csv.drop(1).count { |line| line.start_with?(/1[45]\d/) }
  end
end
