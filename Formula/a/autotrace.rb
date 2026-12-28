class Autotrace < Formula
  desc "Convert bitmap to vector graphics"
  homepage "https://autotrace.sourceforge.net/"
  url "https://github.com/autotrace/autotrace/archive/refs/tags/0.50.1.tar.gz"
  sha256 "5161101df29886a08eee23b73b170e3710c7862661746a3f918e3ec288caf462"
  license all_of: ["GPL-2.0-or-later", "LGPL-2.1-or-later"]
  head "https://github.com/autotrace/autotrace.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "43ccf7ac9a4a1bd5ecaccbc69e445e4f6c8c9a0aa944bc45d1247620e87b4b9a"
    sha256 cellar: :any, arm64_golden_gate: "7857caf35d6f05b39f8bc7b16b87ac59cd601be8334fbb19563adff41b40ae37"
    sha256 cellar: :any, arm64_tahoe:       "c004549c794f1f0193834e6eeaa5e75de18bfc6f957e5c65a5759ed5f43b02ed"
    sha256 cellar: :any, arm64_sequoia:     "c6b592745fbbf4eb62a15d643912cfcc42083cf6c4984688a268e9e6eac1c58b"
    sha256               arm64_linux:       "0d40976a6252ebc0fa3f07f16c65bb49fe56818e5d6ed4dcdcfb40aaad52f61b"
    sha256               x86_64_linux:      "321aead0de0571a1ba13615873333dd3b382709146582f1cbdbb66a7243136c6"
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
