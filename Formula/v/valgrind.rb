class Valgrind < Formula
  desc "Dynamic analysis tools (memory, debug, profiling)"
  homepage "https://www.valgrind.org/"
  url "https://sourceware.org/pub/valgrind/valgrind-3.28.1.tar.bz2"
  sha256 "7e3b7a78a2a98bb66152568307c6ada34fa792f5a284d4b684b8dabae508edcb"
  license "GPL-2.0-or-later"
  compatibility_version 1

  livecheck do
    url "https://sourceware.org/pub/valgrind/"
    regex(/href=.*?valgrind[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "bec3cbc3827c1776bbcfcccdf9b7ba46357996dec8010e283687190c44ff2c8c"
    sha256 arm64_linux:  "8405a4eab359e914db2bf173c31d0209406775f468381cfb3cf9a7591c5c2fc0"
    sha256 x86_64_linux: "56189d66a2bb2e3f3d0eb68dc4063d1a09c03741466d961a6fdb5e036e8da5d7"
  end

  head do
    url "https://sourceware.org/git/valgrind.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "libtool" => :build
  end

  depends_on :linux

  deny_network_access!

  def install
    args = %W[
      --disable-dependency-tracking
      --prefix=#{prefix}
      --enable-only64bit
      --without-mpicc
    ]

    system "./autogen.sh" if build.head?

    system "./configure", *args
    system "make"
    system "make", "install"
  end

  test do
    assert_match "usage", shell_output("#{bin}/valgrind --help")
  end
end
