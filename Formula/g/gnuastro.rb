class Gnuastro < Formula
  desc "Astronomical data manipulation and analysis utilities and libraries"
  homepage "https://www.gnu.org/software/gnuastro/"
  url "https://ftpmirror.gnu.org/gnuastro/gnuastro-0.24.tar.gz"
  sha256 "c4e6401eee5d81619b82d8d18a6447851b36e0754118ebf5bdfac7a03194f981"
  license "GPL-3.0-or-later"
  revision 1

  bottle do
    manifest_sha256 "f7b7356de5d2acde617e1ad5b9f57c1d4082a1f5aa4143661b6f89ed672668e4"
    sha256 arm64_golden_gate: "439e557f29a7bae6a832bdb8e684097a923b1a086b86204800ba0d3a58819c37"
    sha256 arm64_tahoe:       "9e8a3131e7fabb5847f675db02e94c6d5ada98fadd09fde53b9f2a1fd291e3b1"
    sha256 arm64_sequoia:     "782195b74a97d81d080583ffa2d970cf6e8bafb25b948afa589004598bf1619e"
    sha256 arm64_linux:       "811b23555e41ad03f0dbe69cda030f3fa710cee4dd78eaf31f5bf501ecb26180"
    sha256 x86_64_linux:      "bcb7872588055a1939d4ca8025c20df5b2dbf1467c5c703de3e26a878a7f2245"
  end

  depends_on "pkgconf" => :build
  depends_on "cfitsio"
  depends_on "gsl"
  depends_on "jpeg-turbo"
  depends_on "libgit2"
  depends_on "libtiff"
  depends_on "libtool"
  depends_on "wcslib"

  deny_network_access!

  def install
    args = %W[
      --with-gsl=#{formula_opt_prefix("gsl")}
      --with-cfitsio=#{formula_opt_prefix("cfitsio")}
      --with-wcslib=#{formula_opt_prefix("wcslib")}
    ]
    system "./configure", *args, *std_configure_args
    system "make", "install"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/asttable --version")
    system bin/"astarithmetic", "10", "10", "2", "makenew", "3", "constant", "int8", "-oint-1.fits"
    system bin/"astarithmetic", "10", "10", "2", "makenew", "7", "constant", "int8", "-oint-2.fits"
    system bin/"astarithmetic", "int-1.fits", "-h1", "int-2.fits", "-h1", "+", "--output=addition.fits"
    assert_path_exists testpath/"int-1.fits"
    assert_path_exists testpath/"int-2.fits"
    assert_path_exists testpath/"addition.fits"
    assert_equal "1", shell_output("#{bin}/astfits addition.fits --hasimagehdu").strip
    naxis, naxis1, naxis2 = shell_output("#{bin}/astfits addition.fits -h1 --keyvalue=NAXIS,NAXIS1,NAXIS2 -q").split
    assert_equal "2",  naxis
    assert_equal "10", naxis1
    assert_equal "10", naxis2
    min, max = shell_output("#{bin}/aststatistics addition.fits -h1 --minimum --maximum -q").split.map(&:to_f)
    assert_equal 10.0, min
    assert_equal 10.0, max

    jpg_fits = testpath/"from-jpeg.fits"
    tiff_fits = testpath/"from-tiff.fits"
    system bin/"astconvertt", test_fixtures("test.jpg"), "--output=#{jpg_fits}"
    system bin/"astconvertt", test_fixtures("test.tiff"), "--hdu=0", "--output=#{tiff_fits}"
    assert_path_exists jpg_fits
    assert_path_exists tiff_fits
    assert_equal "1", shell_output("#{bin}/astfits #{jpg_fits} --hasimagehdu").strip
    assert_equal "1", shell_output("#{bin}/astfits #{tiff_fits} --hasimagehdu").strip
  end
end
