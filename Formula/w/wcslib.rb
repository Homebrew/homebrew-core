class Wcslib < Formula
  desc "Library and utilities for the FITS World Coordinate System"
  homepage "https://www.atnf.csiro.au/computing/software/wcs/"
  url "https://www.atnf.csiro.au/computing/software/wcs/wcslib-releases/wcslib-8.10.tar.bz2"
  sha256 "b394d3306da9a52410f056136911496e599b5c48f1cff2f221563697077bbd8d"
  license "LGPL-3.0-or-later"
  revision 1
  compatibility_version 1

  livecheck do
    url :homepage
    regex(/href=.*?wcslib[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "2654f73e4dcc8c82aeb8f118ef20ccae4359fbc8c23630e9ca23dd78dba366b7"
    sha256 cellar: :any, arm64_golden_gate: "32e805377e407454ccac3320db40b99d5616e1257b1213dfcb5edf9f277e1b08"
    sha256 cellar: :any, arm64_tahoe:       "31cd8b1c229d336f088796df96eda15348c3832464103ee4b8b48863990bf27c"
    sha256 cellar: :any, arm64_sequoia:     "9bf56fd9ea75798c3229d30701b60604c5e98f410f94cc26e1e6d41dd966edd5"
    sha256 cellar: :any, arm64_linux:       "fe787f890081798da3d99442754b34fdb1426157134d529ea660824337f4caf9"
    sha256 cellar: :any, x86_64_linux:      "99d397a190716d23121857a0f0b8d2cd229af3dd9ea57d961a12a71691fca46a"
  end

  depends_on "cfitsio"

  deny_network_access!

  def install
    # Remove all the revision control files which mention prior GPL license
    # to avoids accidentally compiling GPL code which would impact license.
    rm_r buildpath.glob("**/RCS/")

    system "./configure", "--disable-fortran",
                          "--with-cfitsiolib=#{formula_opt_lib("cfitsio")}",
                          "--with-cfitsioinc=#{formula_opt_include("cfitsio")}",
                          "--without-pgplot",
                          *std_configure_args
    system "make", "install"
  end

  test do
    piped = "SIMPLE  =" + (" "*20) + "T / comment" + (" "*40) + "END" + (" "*2797)
    pipe_output("#{bin}/fitshdr", piped, 0)
  end
end
