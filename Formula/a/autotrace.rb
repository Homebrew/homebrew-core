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
    manifest_sha256 "9973001a4e2e218d022f7bfe1f9e90694bf8d892816c2a7482d880270f70a6e3"
    sha256 cellar: :any, arm64_golden_gate: "b66192ebdd9b1631461c515ed0483afae9085644258815370ffdd075c9daad58"
    sha256 cellar: :any, arm64_tahoe:       "0af058c75ce7d19ccbd69a956bce38f28d820a466e490da95899057b67a721c5"
    sha256 cellar: :any, arm64_sequoia:     "cca57fe95a256ebc3780d47fb82215e83d8ddc9e555f8fe1c3e6915c7e06675a"
    sha256               arm64_linux:       "8966390f18b3aa1662e80b6c45cbd1a006721d3024eccdbc255aa6287d014107"
    sha256               x86_64_linux:      "2daecc0aa3e2f5b4559bb8859ee68e94bf1fc1a62bde1ab85f5facab9b67904a"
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
