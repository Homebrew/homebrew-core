class Autotrace < Formula
  desc "Convert bitmap to vector graphics"
  homepage "https://autotrace.sourceforge.net/"
  url "https://github.com/autotrace/autotrace/archive/refs/tags/0.40.0.tar.gz"
  sha256 "311f5c54ace697a4f151c5e653586d7b98cd38ee6baecdf6bc170014e61ad6e1"
  license all_of: ["GPL-2.0-or-later", "LGPL-2.1-or-later"]
  head "https://github.com/autotrace/autotrace.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "7d32b9b734c157717f9842c18fcc8045b63a5f4329b45584d2e87c27917c3e6e"
    sha256 cellar: :any, arm64_golden_gate: "56cf20268ffa700dde79aaa68d0d7c00095e8a7b581b956d6d1c1a75b84de30b"
    sha256 cellar: :any, arm64_tahoe:       "120c3f4a6697ba8fbdbc23197f5429b248c495c11b9f5bfa99c104387f85dbc0"
    sha256 cellar: :any, arm64_sequoia:     "fc5843a2482309f8c3251a05292360732d21654d4502acc0b86370ea0eab48f1"
    sha256               arm64_linux:       "e26f4bb502e81a312f51b032506ff54953f571ec6964dfd13a1e13a103f6251f"
    sha256               x86_64_linux:      "b9ad42153a786c1f6805d4820f32b7dbdbf9dfc1edfb121215f6f2569ac1e011"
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
