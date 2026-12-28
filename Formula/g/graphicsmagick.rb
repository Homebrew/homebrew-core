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
    manifest_sha256 "5d539b3fcd9c953e91855fc1706ac3c1f500fb0a46fee286b23cbdfe4cadddde"
    sha256 arm64_golden_gate: "f89054c9325ecf1a0e04bc7921f7cab650e9901fd80f123b58b412b5fae54ac7"
    sha256 arm64_tahoe:       "e73445a45e34651dd3db990621b5bcc47f185adb1f8a84494b995df93df0651e"
    sha256 arm64_sequoia:     "f0ae66b575142caf8f7f7ab154590de7980f04df4949c41355ced573f9d7f391"
    sha256 arm64_linux:       "fa4eca42f50436d8f4e2e7ad75685d358f2fff01bc9659b6c6a8eadea7ef8939"
    sha256 x86_64_linux:      "8dcccf3cdfc5a2167f8c98bdebd111e26c035e532f5d15136a12a7df92e8c22f"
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
