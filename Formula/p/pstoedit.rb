class Pstoedit < Formula
  desc "Convert PostScript and PDF files to editable vector graphics"
  homepage "http://www.pstoedit.net/"
  url "https://github.com/woglu/pstoedit/archive/refs/tags/v4.5.tar.gz"
  sha256 "bf61af497b22d0e81247277c85f7e2d0d36e9542439aeee3245e26a18cc809e6"
  license "GPL-2.0-or-later"
  compatibility_version 1

  bottle do
    manifest_sha256 "dfa103f87c0b826a224c33422650aadb4d3fe1164515a09d969866549b114550"
    sha256 arm64_golden_gate: "3e223b74d10fb5cc6a7e6e2594e890c0752d4f40d25881de1739cf3a601e82a2"
    sha256 arm64_tahoe:       "d9c69800bf515c6d3bed90b7d07ee620fb8b9e3483a1d4068b2ef9e9d5ee5b6e"
    sha256 arm64_sequoia:     "cddff966fa147514d6bc353b8accabbacb7a07f1d8ae35bd3b03f7976700a901"
    sha256 arm64_linux:       "4305fa5565ddb7bf2e3f3df66bdbe613b56757a3f2e7970a593395ac32942b37"
    sha256 x86_64_linux:      "0b8d8164b2e7f98fa4fa24e22dc31c0b1139c979c25c2c14c6e2310798378cf6"
  end

  depends_on "autoconf" => :build
  depends_on "autoconf-archive" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build
  depends_on "pkgconf" => :build

  depends_on "gd"
  depends_on "ghostscript"
  depends_on "imagemagick"
  depends_on "libzip"
  depends_on "plotutils"

  deny_network_access!

  def install
    # Workaround for windows only header `io.h`
    inreplace "src/drvsvg.cpp", "#include <io.h>", "#include <unistd.h>\n#include <fcntl.h>"

    system "autoreconf", "--force", "--install", "--verbose"
    system "./configure", "--enable-docs=no", *std_configure_args

    # The GitHub release tarball does not ship the generated manpage (pstoedit.1),
    # so building the doc/ subdir fails. Build/install only src/ and config/.
    system "make", "-C", "src", "install"
    system "make", "-C", "config", "install"
  end

  test do
    system bin/"pstoedit", "-f", "gs:pdfwrite", test_fixtures("test.ps"), "test.pdf"
    assert_path_exists testpath/"test.pdf"
  end
end
