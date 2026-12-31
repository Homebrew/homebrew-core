class Libgeotiff < Formula
  desc "Library and tools for dealing with GeoTIFF"
  homepage "https://github.com/OSGeo/libgeotiff"
  url "https://github.com/OSGeo/libgeotiff/releases/download/1.7.5/libgeotiff-1.7.5.tar.gz"
  sha256 "8307854bb4fe49ae40889229e4648552385b027779d904a0bf9957ba562185ec"
  license "MIT"
  compatibility_version 1

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "59d322589675b4c0762fe7a7d4b187c59a41e3f2742bcd1c8c0c5a6c2cbe227c"
    sha256 cellar: :any, arm64_golden_gate: "4583446a7e6895450aa6f087152f382e3dc37690e66e39df54511eb200066e7e"
    sha256 cellar: :any, arm64_tahoe:       "2576825b6f53d59bc9213f4ea52ac73fb9d40a3c285c313e643a0e7d792174e9"
    sha256 cellar: :any, arm64_sequoia:     "1c6ceb7bf8bb3345923fdfe7aafe3573399552825c029980f1102a45a5d29a07"
    sha256 cellar: :any, arm64_linux:       "153090295879a4643f167080a8d1d7c209f5c3acf0f51af89bbd48f91c03f0e0"
    sha256 cellar: :any, x86_64_linux:      "0b05fde9fb47cccdee738c61d0e07fb5a8824c10e82492e2a2f082a8a9e6f072"
  end

  head do
    url "https://github.com/OSGeo/libgeotiff.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "libtool" => :build
  end

  depends_on "jpeg-turbo"
  depends_on "libtiff"
  depends_on "proj"

  deny_network_access!

  def install
    system "./autogen.sh" if build.head?
    system "./configure", *std_configure_args, "--with-jpeg"
    system "make" # Separate steps or install fails
    system "make", "install"
  end

  test do
    (testpath/"test.c").write <<~C
      #include "geotiffio.h"
      #include "xtiffio.h"
      #include <stdlib.h>
      #include <string.h>

      int main(int argc, char* argv[])
      {
        TIFF *tif = XTIFFOpen(argv[1], "w");
        GTIF *gtif = GTIFNew(tif);
        TIFFSetField(tif, TIFFTAG_IMAGEWIDTH, (uint32) 10);
        GTIFKeySet(gtif, GeogInvFlatteningGeoKey, TYPE_DOUBLE, 1, (double)123.456);

        int i;
        char buffer[20L];

        memset(buffer,0,(size_t)20L);
        for (i=0;i<20L;i++){
          TIFFWriteScanline(tif, buffer, i, 0);
        }

        GTIFWriteKeys(gtif);
        GTIFFree(gtif);
        XTIFFClose(tif);
        return 0;
      }
    C

    system ENV.cc, "test.c", "-I#{include}", "-L#{lib}", "-lgeotiff",
                   "-L#{formula_opt_lib("libtiff")}", "-ltiff", "-o", "test"
    system "./test", "test.tif"
    output = shell_output("#{bin}/listgeo test.tif")
    assert_match(/GeogInvFlatteningGeoKey.*123\.456/, output)
  end
end
