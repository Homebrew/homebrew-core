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
    manifest_sha256 "18459b595ff2938aa14bd2e90e198aa8e9934aec840c744bb6dbab6d0d726fdc"
    sha256 cellar: :any, arm64_golden_gate: "bea188c7a6fc5839c5e9b6941ec7506901fbe6013df3249e37b4030d5c342a18"
    sha256 cellar: :any, arm64_tahoe:       "46942cdb779989c9e5f71c3fce550748f4c48ee8aaba65332a42ef5842cd5840"
    sha256 cellar: :any, arm64_sequoia:     "4d6da353b0e04395ccc8ccf242d8104492dc26ca34406b51b57e6622ab908914"
    sha256               arm64_linux:       "31d9eb5eee333a9bb39c9e6209f014543f19869749ef2ae4b82def1bddbe3304"
    sha256               x86_64_linux:      "2958362275853971166caaa61b452e49cfed3acb74195ef57961f9a592c2e278"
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
