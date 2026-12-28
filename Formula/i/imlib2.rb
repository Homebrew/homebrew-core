class Imlib2 < Formula
  desc "Image loading and rendering library"
  homepage "https://sourceforge.net/projects/enlightenment/"
  url "https://downloads.sourceforge.net/project/enlightenment/imlib2-src/1.13.0/imlib2-1.13.0.tar.gz"
  sha256 "97c2ae4401f0a338d2990704a3b71af9a5a0468a8c5d387eb108f2ca1527f4ce"
  license "Imlib2"
  compatibility_version 1

  bottle do
    rebuild 1
    manifest_sha256 "6041383d68f1974af70a1058c44ebe5adb0f755600c3357215fc8a0c37627f58"
    sha256 arm64_golden_gate: "28e715acae1045043ade881cc50c1faecce0601d816f3e954f6e15aec78b55f7"
    sha256 arm64_tahoe:       "e50932cd732391f8f48896b37473afaec3e427e32c7c9324a85d4577f50a24e6"
    sha256 arm64_sequoia:     "f39472db8d7d9f2279af50a52d244558e50670836a16b374f0e994d76dc001dc"
    sha256 arm64_linux:       "6b0be301aec17ef74933dea22d0a3dadd8e7120197f833b280d8c2b3265f6f21"
    sha256 x86_64_linux:      "0d22e05e89d28d789539534bf34a73ee1bbdcb1a687d62e6bc83d231530cba78"
  end

  depends_on "pkgconf" => :build
  depends_on "freetype"
  depends_on "giflib"
  depends_on "jpeg-turbo"
  depends_on "libpng"
  depends_on "libtiff"
  depends_on "libx11"
  depends_on "libxcb"
  depends_on "libxext"
  depends_on "webp"
  depends_on "xz"

  uses_from_macos "bzip2"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    system "./configure", "--disable-silent-rules",
                          "--enable-amd64=no",
                          "--without-heif",
                          "--without-id3",
                          "--without-j2k",
                          "--without-jxl",
                          "--without-ps",
                          "--without-svg",
                          "--with-webp",
                          *std_configure_args
    system "make", "install"
  end

  test do
    system bin/"imlib2_conv", test_fixtures("test.png"), "test.webp"

    (testpath/"test.c").write <<~C
      #define X_DISPLAY_MISSING
      #include <Imlib2.h>
      #include <stdio.h>

      int main(void) {
        Imlib_Image image = imlib_load_image_immediately("test.webp");
        if (!image)
          return 1;

        imlib_context_set_image(image);
        printf("%s %dx%d", imlib_image_format(), imlib_image_get_width(), imlib_image_get_height());
        imlib_free_image();
        return 0;
      }
    C
    system ENV.cc, "test.c", "-I#{include}", "-L#{lib}", "-lImlib2", "-o", "test"
    assert_equal "webp 8x8", shell_output("./test")
  end
end
