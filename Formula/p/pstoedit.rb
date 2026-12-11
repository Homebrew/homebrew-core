class Pstoedit < Formula
  desc "Convert PostScript and PDF files to editable vector graphics"
  homepage "http://www.pstoedit.net/"
  url "https://github.com/woglu/pstoedit/archive/refs/tags/v4.4.tar.gz"
  sha256 "da1ba1f1ef9c96f2b8845fafb430f0492314eafb7570976f4c5b44a97bb20fd3"
  license "GPL-2.0-or-later"
  compatibility_version 1

  bottle do
    manifest_sha256 "5982bb914532a348c9c9cf8fd84c98639d2fa2586ace0f3ae55ee8587ed67c4f"
    sha256 arm64_golden_gate: "5f12ab37f24c5d17277f9799b0f135b48fd0cede92d3fadcccef385eb5545225"
    sha256 arm64_tahoe:       "b194b6249adcda06b93d8d9717fdec04979fac5fd1c3241b1cd4408b8140157e"
    sha256 arm64_sequoia:     "dfdbdba761d14f35ee5ad2b84862c2f198964eb649c3e5a92188e011abe279a6"
    sha256 arm64_linux:       "1ca179f3af3e4a1b3a214779196bfa295065cdd333127886b693a9789b6290eb"
    sha256 x86_64_linux:      "e361f9b8418688324382bb2889e1afdf63dafa353d945a7e2e284fc931c7950e"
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
