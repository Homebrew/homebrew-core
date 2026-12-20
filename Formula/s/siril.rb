class Siril < Formula
  desc "Astronomical image processing tool"
  homepage "https://www.siril.org"
  license "GPL-3.0-or-later"
  revision 1

  stable do
    url "https://free-astro.org/download/siril-1.4.6.tar.bz2"
    sha256 "051040a0819f70397630130945e1e99aed511308331c6fb35cd4fbcb4b195105"

    depends_on "gtk+3"
    depends_on "gtksourceview4"
  end

  livecheck do
    url "https://siril.org/download/"
    regex(/href=.*?siril[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "a1472ab877125488d5e6651938d320b2bc928341bafa9f93b0cd8a64d111b5d3"
    sha256 arm64_golden_gate: "3b1f17e8b8de8a01a7ce27724c787ff1d2b8d1ec77fed129ed92ec71791da73f"
    sha256 arm64_tahoe:       "71622ba5e0bb26befe336e964449fdfdc26d657ace52bbc19df888afa86ed54b"
    sha256 arm64_sequoia:     "7734c863e8d4b38614d78309503a50893ddf82802621531c12af530f7a26800b"
    sha256 arm64_linux:       "eb640707b0c89fb1f11441c115cadf531cc4e8c67afff7509b598a9b3733b73a"
    sha256 x86_64_linux:      "ad40b96f78ea6cea74e8228aa2a8bf57d15d572377f661b694ceed16ea7693ed"
  end

  head do
    url "https://gitlab.com/free-astro/siril.git", branch: "master"

    depends_on "gtk4"
    depends_on "gtksourceview5"
  end

  depends_on "cmake" => :build
  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build

  depends_on "cairo"
  depends_on "cfitsio"
  depends_on "exiv2"
  depends_on "ffmpeg"
  depends_on "ffms2"
  depends_on "fftw"
  depends_on "gdk-pixbuf"
  depends_on "glib"
  depends_on "gsl"
  depends_on "healpix"
  depends_on "jpeg-turbo"
  depends_on "jpeg-xl"
  depends_on "libgit2"
  depends_on "libheif"
  depends_on "libpng"
  depends_on "libraw"
  depends_on "libtiff"
  depends_on "little-cms2"
  depends_on "opencv"
  depends_on "pango"
  depends_on "wcslib"
  depends_on "yyjson"

  uses_from_macos "perl" => :build
  uses_from_macos "curl"

  on_macos do
    depends_on "gettext"
    depends_on "libomp"
  end

  deny_network_access!

  def install
    args = %w[
      --force-fallback-for=kplot
      -DlibXISF=false
      -Dcriterion=false
    ]

    system "meson", "setup", "_build", *args, *std_meson_args
    system "meson", "compile", "-C", "_build", "--verbose"
    system "meson", "install", "-C", "_build"
  end

  test do
    system bin/"siril", "-v"
  end
end
