class Gnuastro < Formula
  desc "Astronomical data manipulation and analysis utilities and libraries"
  homepage "https://www.gnu.org/software/gnuastro/"
  url "https://ftpmirror.gnu.org/gnuastro/gnuastro-0.24.tar.gz"
  sha256 "c4e6401eee5d81619b82d8d18a6447851b36e0754118ebf5bdfac7a03194f981"
  license "GPL-3.0-or-later"
  revision 1

  bottle do
    rebuild 1
    manifest_sha256 "34a7831df3ad2cc29da08248a00308ae9bdfa53fafba7beaf100761d9a21272c"
    sha256 arm64_golden_gate: "2a78487271fe0e52121f127ab3047b1551f0b04875ba3b779408bd9af11fa551"
    sha256 arm64_tahoe:       "0ea7f7c21d2c2cb5bfe5e28bc5c713a054eaee0dc0a9332bbd6fd35513f786a8"
    sha256 arm64_sequoia:     "bdecce536f87dfd5990e32a7ba2fc20eae8e454bbe5d78a54636205f53317a8e"
    sha256 arm64_sonoma:      "e8fa06180cc7280f1d8b36efcae5107e4bbbd5f3426ec3feafe6e43780b429f7"
    sha256 sonoma:            "c259c00499eed3141ee5487b88156d000351b918ded15c5761115b8820f797f6"
    sha256 arm64_linux:       "497105abef07079083f746d51e72b217b124df950d28369fc3b4887321d1325f"
    sha256 x86_64_linux:      "950a234cf681d54c30ebff2c2444684bf3785a679dbceee9220f1cc860bedf6c"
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
