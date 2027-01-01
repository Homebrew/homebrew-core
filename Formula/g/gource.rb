class Gource < Formula
  desc "Version Control Visualization Tool"
  homepage "https://gource.io/"
  url "https://github.com/acaudwell/Gource/releases/download/gource-0.56/gource-0.56.tar.gz"
  sha256 "332d89b9a979b17417fbce0edd72b19914f1409fd126a13d11787d0e15dc0d79"
  license "GPL-3.0-or-later"
  revision 2

  bottle do
    manifest_sha256 "52911b5c2938cb250a0e9d40d48be7c421e4154b8a91a35455eff61b98eb5d5d"
    sha256 arm64_golden_gate: "8c9328e89a072274e444beb7e0bf4115d39f6296aef375a11788d8cd51857045"
    sha256 arm64_tahoe:       "4b19e2f3eb76a7492e6513fcda552ef08b4b265922a8193c25b6a5d7cc4f9b50"
    sha256 arm64_sequoia:     "6f0354acf720fc6126fc192b83ec83b221fb9f7ae36a8a3a2c671769b7cfd751"
    sha256 arm64_linux:       "fb4b6fc1ef2c3297e3c5d3a7279b494944ecd0c620bd4d4c3a2771ced4b68b81"
    sha256 x86_64_linux:      "5f3834fe734ac068baa2768f086a9c733bbce7ae10b79439a744626366f3bbdc"
  end

  head do
    url "https://github.com/acaudwell/Gource.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "libtool" => :build
  end

  depends_on "glm" => :build
  depends_on "pkgconf" => :build

  depends_on "boost"
  depends_on "freetype"
  depends_on "glew"
  depends_on "libpng"
  depends_on "pcre2"
  depends_on "sdl2-compat"
  depends_on "sdl2_image"

  on_linux do
    depends_on "libglvnd"
    depends_on "mesa-glu"
  end

  deny_network_access!

  def install
    ENV.append "LDFLAGS", "-pthread" if OS.linux?

    system "autoreconf", "--force", "--install", "--verbose" if build.head?

    system "./configure", "--disable-silent-rules",
                          "--with-boost=#{formula_opt_prefix("boost")}",
                          "--without-x",
                          *std_configure_args
    system "make", "install"
  end

  test do
    system bin/"gource", "--help"
  end
end
