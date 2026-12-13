class Siril < Formula
  desc "Astronomical image processing tool"
  homepage "https://www.siril.org"
  license "GPL-3.0-or-later"
  revision 3

  stable do
    url "https://free-astro.org/download/siril-1.4.5.tar.bz2"
    sha256 "ed30edc3535d6f8fde2cf84f23039db7c87380f16df740936bdc75362fa50a6d"

    depends_on "gtk+3"
    depends_on "gtksourceview4"
  end

  livecheck do
    url "https://siril.org/download/"
    regex(/href=.*?siril[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "04a177f3903ba8b8a46b9a26956289c4ee356ce4ff9d1164299d747a1f3f5914"
    sha256 arm64_golden_gate: "8b55cfb6aa47f0dafda23eb9d51118861fc2d9e86540c5ca7a73e12903d6dd8d"
    sha256 arm64_tahoe:       "a7cc01422f52aea1c1dcd907595a8ae9778a44dcc6b2b7e4746ae65b6fdb699b"
    sha256 arm64_sequoia:     "fe5f360e4c6121afaca6ef14ccbcd72bc955dedf26c8ff4a8270c4af18cc7159"
    sha256 arm64_linux:       "4cb8e3e2d87725bbcdc1f4e9cc825b0748a87052694edafc6210c67c9a540412"
    sha256 x86_64_linux:      "9aa9c6d179c6eea36b30b5c6720338a88939e480055186221343168ebe927b21"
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
    # OpenCV 5.1.0 removed `Mat_` comma initializers, so build these vectors from `Matx` instead
    inreplace "src/opencv/opencv.cpp", /\(Mat_<double>\(3,1\) << ([^()]+?)\)/, "Mat(Matx31d(\\1))"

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
