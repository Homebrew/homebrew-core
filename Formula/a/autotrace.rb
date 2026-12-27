class Autotrace < Formula
  desc "Convert bitmap to vector graphics"
  homepage "https://autotrace.sourceforge.net/"
  url "https://github.com/autotrace/autotrace/archive/refs/tags/0.50.0.tar.gz"
  sha256 "7637ab581952d2075adb53eb36676de010e4c4198641897e206868dc775d6a24"
  license all_of: ["GPL-2.0-or-later", "LGPL-2.1-or-later"]
  head "https://github.com/autotrace/autotrace.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "098a7ee7f6cc162039426de39e8461963b695dad78237c228375d860efe88fb1"
    sha256 cellar: :any, arm64_golden_gate: "61598b0c2cb922d2bdad0e8aa7c0dc16ba37d1d4a5c8ce932adafbb51ba6e5e7"
    sha256 cellar: :any, arm64_tahoe:       "edd64b69f71ec056b2d26e3bfba4c7bba894d0dc5621c8b68b674f787b0dee34"
    sha256 cellar: :any, arm64_sequoia:     "31ca526d5527d407fcd16c6bdbe2aed98171d51983d881a3fc1a4d9e30ad321d"
    sha256               arm64_linux:       "d27d50fbe243c6e8d88e1d360d792ce048f75927cf3f48ab516dbab778df3edc"
    sha256               x86_64_linux:      "53c734adbf865face5e9c2295d2f6f57c5a9c48c5789bc1436484efe812fe724"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "gettext" => :build
  depends_on "intltool" => :build
  depends_on "libtool" => :build
  depends_on "pkgconf" => :build

  depends_on "glib"
  depends_on "imagemagick"
  depends_on "libpng"
  depends_on "libtiff"
  depends_on "pstoedit"

  uses_from_macos "perl" => :build

  on_macos do
    depends_on "fontconfig"
    depends_on "freetype"
    depends_on "gettext"
    depends_on "liblqr"
    depends_on "libomp"
    depends_on "libtool"
    depends_on "little-cms2"
    depends_on "zstd"
  end

  on_linux do
    depends_on "perl-xml-parser" => :build
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    system "./autogen.sh"
    system "./configure", "--enable-magick-readers",
                          "--mandir=#{man}",
                          *std_configure_args
    system "make", "install"
  end

  test do
    system "convert", "-size", "1x1", "canvas:black", "test.png"
    system "convert", "test.png", "test.bmp"
    output = shell_output("#{bin}/autotrace -output-format svg test.bmp")
    assert_match "<svg", output
  end
end
