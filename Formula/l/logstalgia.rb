class Logstalgia < Formula
  desc "Web server access log visualizer with retro style"
  homepage "https://logstalgia.io/"
  url "https://github.com/acaudwell/Logstalgia/releases/download/logstalgia-1.1.5/logstalgia-1.1.5.tar.gz"
  sha256 "028936e9f663c877d6969ad25f145c7b420797e9a3e01c6c184815ed8309f481"
  license "GPL-3.0-or-later"
  revision 2
  head "https://github.com/acaudwell/Logstalgia.git", branch: "master"

  bottle do
    manifest_sha256 "38e866dfeafaa0cf185934d8c89d7983fe5ce01036b6dc085bc004e1410b39a8"
    sha256 arm64_golden_gate: "4c01975e289d8d9d6214f8f9e9823df96f5678c3e2f5017d4717571cfc1c9134"
    sha256 arm64_tahoe:       "95bf0cf439f586545cee924180d9d4ee9ebb7e33e466953aa13e4d2dc186b8f8"
    sha256 arm64_sequoia:     "2af12f41abe1be7e848a8af6b0835f880514d984d73d3d871edac3f7ba369aa3"
    sha256 arm64_linux:       "46a3c0885ffcfbf35a611ed173b74296ba3c42c4f0b28b9b67b9f511cac16669"
    sha256 x86_64_linux:      "6283a5f6b6cd2fc753c318660c8d181335c0a742cf28c1d3cb123a0790d36045"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "glm" => :build
  depends_on "libtool" => :build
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
    ENV.cxx11 # to build with boost>=1.85

    system "autoreconf", "--force", "--install", "--verbose"
    system "./configure", "--disable-silent-rules",
                          "--with-boost-libdir=#{formula_opt_lib("boost")}",
                          *std_configure_args
    system "make"
    system "make", "install"
  end

  test do
    assert_match "Logstalgia v1.", shell_output("#{bin}/logstalgia --help")
  end
end
