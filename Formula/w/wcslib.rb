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
    rebuild 1
    manifest_sha256 "827fdbc3baa04b1ed74903bfc525b6aba5c3e949723e98966f3596ec5636e022"
    sha256 cellar: :any, arm64_golden_gate: "fa72142ed8a39935ed2170a823ccddd940241be9e5dfdc717ef9c930c3535f28"
    sha256 cellar: :any, arm64_tahoe:       "715b466955be6fd5621af3d96f2bb4fcba918216fdb1d9e4c3965bd3d9d7581d"
    sha256 cellar: :any, arm64_sequoia:     "f0e5fd72f4d0833aa3dc588c487e64761295df5b5ff75f20a29448176a5f7eaf"
    sha256 cellar: :any, arm64_linux:       "473c39be7cb4c476c8ae2a623f1e66276d9ad42a7af6678518e7736a65c72ba0"
    sha256 cellar: :any, x86_64_linux:      "5cb262a74465ddc71d85bc14686da3324dc3d0c5f52e7990acfa2cccaf5ff57b"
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
