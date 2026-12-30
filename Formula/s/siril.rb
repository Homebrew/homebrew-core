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
    manifest_sha256 "b04cbdf29f27b61a28d89a167d25cea303d117748a1f72d359cdd0d1b861978b"
    sha256 arm64_golden_gate: "668dc5a060f63235e28e1cbd9a48e8a03afa1625af08bae0157abedcbd900242"
    sha256 arm64_tahoe:       "edac5403fa0fa7eeb89068c329526e8983be22ffc2c17aacab1f823102712d4f"
    sha256 arm64_sequoia:     "ba70bd0052fb2805108deb3fce818d6e98c976f170f5f082abb1bf52b1541ab6"
    sha256 arm64_linux:       "122add1d5cf730a0d4901a2778a43ed97af482db9aa97595a50c1efa44ee6938"
    sha256 x86_64_linux:      "036c3d2382be6504c76f99d8f52e0f07de01d225638dc2bc968194c76a76ea19"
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
