class Graphicsmagick < Formula
  desc "Image processing tools collection"
  homepage "https://graphicsmagick.sourceforge.io/"
  url "https://downloads.sourceforge.net/project/graphicsmagick/graphicsmagick/1.3.50/GraphicsMagick-1.3.50.tar.xz"
  sha256 "86d0e17c428ca8fbd7a313879831a2d3cd8f62ff436ab906fdec0b9b83a13d8f"
  license "MIT"
  revision 1
  compatibility_version 1
  head "http://hg.code.sf.net/p/graphicsmagick/code", using: :hg

  livecheck do
    url "https://sourceforge.net/projects/graphicsmagick/rss?path=/graphicsmagick"
  end

  bottle do
    manifest_sha256 "69919579e79d8aa39aa8c882c0b88c9f16c686f10ff97c5307c56ce35fdc8a0b"
    sha256 arm64_golden_gate: "00b35dcf827091f86ab84f6bfd4e001a9695ae07fdf2395dda0d88732d6cd69f"
    sha256 arm64_tahoe:       "7b9503b994e8402599e6a9e7445959245f88b5d7566e94fedf370ece5b8d21cd"
    sha256 arm64_sequoia:     "e12467a075fa3a64f38e9d633fe8deb7f1cf7f4618ee85da67c66dd54d2bdc7b"
    sha256 arm64_linux:       "ac9ec13a847e6ae78fd213a743e3e3bdd96b917ea144b5d8af5ef813dd2384d9"
    sha256 x86_64_linux:      "d3d5d66710137b06979afee487430477b2ec40f225f7cacd4cb1934d3caa36fb"
  end

  depends_on "pkgconf" => :build

  depends_on "freetype"
  depends_on "jasper"
  depends_on "jpeg-turbo"
  depends_on "jpeg-xl"
  depends_on "libheif"
  depends_on "libpng"
  depends_on "libtiff"
  depends_on "libtool"
  depends_on "little-cms2"
  depends_on "webp"
  depends_on "zstd"

  uses_from_macos "bzip2"
  uses_from_macos "libxml2"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  skip_clean :la

  deny_network_access!

  def install
    args = %W[
      --disable-openmp
      --disable-static
      --enable-shared
      --with-modules
      --with-quantum-depth=16
      --without-lzma
      --without-x
      --without-gslib
      --with-gs-font-dir=#{HOMEBREW_PREFIX}/share/ghostscript/fonts
      --without-wmf
      --with-jxl
    ]
    # versioned stuff in main tree is pointless for us
    inreplace "configure", "${PACKAGE_NAME}-${PACKAGE_VERSION}", "${PACKAGE_NAME}"
    system "./configure", *args, *std_configure_args
    system "make", "install"

    # Avoid rebuilding dependents that hard-code the prefix.
    inreplace (lib/"pkgconfig").glob("*.pc"), prefix, opt_prefix
  end

  test do
    fixture = test_fixtures("test.png")
    assert_match "PNG 8x8+0+0", shell_output("#{bin}/gm identify #{fixture}")
  end
end
