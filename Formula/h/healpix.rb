class Healpix < Formula
  desc "Hierarchical Equal Area isoLatitude Pixelization of a sphere"
  homepage "https://healpix.sourceforge.io"
  url "https://downloads.sourceforge.net/project/healpix/Healpix_3.83/Healpix_3.83_2024Nov13.tar.gz"
  version "3.83"
  sha256 "8876c18efc596fd706b2a004ac15f2fb60b795f2db6fbabea9d8ccf549531dda"
  license "GPL-2.0-or-later"
  revision 3
  compatibility_version 1

  no_autobump! because: :incompatible_version_format

  bottle do
    manifest_sha256 "5df86091a56fa37035443a31cefeab208c910c29855dc33c88e1dc3d7c668a63"
    sha256 cellar: :any, arm64_golden_gate: "afeb51efbd07680c80d68ff731e2ccb41ef2ea2df606acf0a69b53cf27655302"
    sha256 cellar: :any, arm64_tahoe:       "d098c3c45e65990e523ac486a4c7ecdde4b59ebceca425ed95502ca19598d609"
    sha256 cellar: :any, arm64_sequoia:     "5cac39e3ee0adaff5301f44d7bdb02b2e8cd837a9307f26f9c512d8eb174b96c"
    sha256 cellar: :any, arm64_linux:       "8625c57b9d61e4dcd90ba52c19895f3f9781f6bf66771ebb3d80fd730f2d078a"
    sha256 cellar: :any, x86_64_linux:      "f6e6c646b8e87c3bec77052b2d21b1da36c727194aa44b5318387d1a75704600"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build
  depends_on "pkgconf" => :build
  depends_on "cfitsio"

  deny_network_access!

  def install
    cd "src/C/autotools" do
      system "autoreconf", "--force", "--install", "--verbose"
      system "./configure", "--disable-silent-rules", *std_configure_args
      system "make", "install"
    end

    cd "src/common_libraries/libsharp" do
      system "./configure", "--disable-silent-rules", *std_configure_args
      system "make", "install"
    end

    cd "src/cxx" do
      ENV["SHARP_CFLAGS"] = "-I#{include}"
      ENV["SHARP_LIBS"] = "-L#{lib} -lsharp"
      system "./configure", "--disable-silent-rules", *std_configure_args
      system "make", "install"
    end
  end

  test do
    (testpath/"test.cxx").write <<~CPP
      #include <math.h>
      #include <stdio.h>
      #include "chealpix.h"
      int main(void) {
        long nside, npix, pp, ns1;
        nside = 1024;
        for (pp = 0; pp < 14; pp++) {
          nside = pow(2, pp);
          npix = nside2npix(nside);
          ns1  = npix2nside(npix);
        }
      };
    CPP

    system ENV.cxx, "-o", "test", "test.cxx", "-L#{lib}", "-lchealpix"
    system "./test"
  end
end
