class Gnuastro < Formula
  desc "Astronomical data manipulation and analysis utilities and libraries"
  homepage "https://www.gnu.org/software/gnuastro/"
  url "https://ftpmirror.gnu.org/gnuastro/gnuastro-0.24.tar.gz"
  sha256 "c4e6401eee5d81619b82d8d18a6447851b36e0754118ebf5bdfac7a03194f981"
  license "GPL-3.0-or-later"
  revision 2

  bottle do
    manifest_sha256 "94078698ef1436db9012f606f103f030ef742e7e7f517fcd6b57efc5777b2e0c"
    sha256 arm64_golden_gate: "0822d79efaf9fbad170c79bbcd34b621b4b46432141606736c03b6d9451b6049"
    sha256 arm64_tahoe:       "1aac7adcb7a50c5b44794303ac61af5fad1d7be520b209dda41980d39080ea97"
    sha256 arm64_sequoia:     "bd383cfaaee66aa308a653215b79f9757ac3fcf1e39d34a39ae8e866b864b528"
    sha256 arm64_linux:       "a2cd8477e794e249e0102bac01b62d0e6e813e5dc1a031aae49bdade1dc90c62"
    sha256 x86_64_linux:      "1aa833822f1e88c4434ae3891a996cea48f9301c1a863e1c809eeed5580ba68d"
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
