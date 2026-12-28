class Libicns < Formula
  desc "Library for manipulation of the macOS .icns resource format"
  homepage "https://icns.sourceforge.io/"
  url "https://downloads.sourceforge.net/project/icns/libicns-0.8.1.tar.gz"
  mirror "https://deb.debian.org/debian/pool/main/libi/libicns/libicns_0.8.1.orig.tar.gz"
  sha256 "335f10782fc79855cf02beac4926c4bf9f800a742445afbbf7729dab384555c2"
  license any_of: ["LGPL-2.0-or-later", "LGPL-2.1-or-later"]
  revision 6

  bottle do
    manifest_sha256 "6388313590a38f11b737b0015adc4f84ac6e0581b4a449b0b544a2a3bff3e3b6"
    sha256 cellar: :any, arm64_golden_gate: "4aac49f53898770d786cdaed517933285f7de7851686c49b9fa64370bebf2dac"
    sha256 cellar: :any, arm64_tahoe:       "3c7de6e55ec46d48ce7311311d908ada6650addf17f0a263c91910fa60ba52f4"
    sha256 cellar: :any, arm64_sequoia:     "80a93eaee4ddd692b495cd91684b1ad54e4c17f5fb6548dbecfe6be02826cd3e"
    sha256 cellar: :any, arm64_linux:       "dc2a713aac1a414a042191a47da5a40f3f288b1606609c026b31d329250b3e6e"
    sha256 cellar: :any, x86_64_linux:      "6bb402764a77092c359f692fe2d1c779acc4971d8e8bd5a3e038d376d536e6c5"
  end

  depends_on "jasper"
  depends_on "libpng"

  # Fix -flat_namespace being used on Big Sur and later.
  patch do
    file "Patches/libtool/configure-pre-0.4.2.418-big_sur.diff"
  end

  deny_network_access!

  def install
    # Fix for libpng 1.5
    inreplace "icnsutils/png2icns.c",
      "png_set_gray_1_2_4_to_8",
      "png_set_expand_gray_1_2_4_to_8"

    # Fix compile with newer Clang
    ENV.append_to_cflags "-Wno-implicit-function-declaration" if DevelopmentTools.clang_build_version >= 1403

    system "./configure", "--disable-debug", "--disable-dependency-tracking",
                          "--prefix=#{prefix}"
    system "make", "install"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <stdio.h>
      #include "icns.h"
      int main(void)
      {
        int    error = 0;
        FILE            *inFile = NULL;
        icns_family_t  *iconFamily = NULL;
        icns_image_t  iconImage;
        return 0;
      }
    C
    system ENV.cc, "-L#{lib}", "-licns", testpath/"test.c", "-o", "test"
    system "./test"
  end
end
