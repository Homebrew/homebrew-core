class Dopewars < Formula
  desc 'Free rewrite of a game originally based on "Drug Wars"'
  homepage "https://dopewars.sourceforge.io"
  url "https://downloads.sourceforge.net/project/dopewars/dopewars/1.7.1/dopewars-1.7.1.tar.gz"
  sha256 "4dc2c018b59de2c4f3ed57241e92732511df0752b5bd08ce9ce2ab9ed29f821d"
  license "GPL-2.0-or-later"

  bottle do
    manifest_sha256 "993adf6c54e5fb9b37461835f2c51224ef450dfc856547324643f566ce72891d"
    sha256 arm64_golden_gate: "7d054aaa0b5b3860bc8df6cb2f5248eb3fc49ff83d12439c96539baf923c47d3"
    sha256 arm64_tahoe:       "67b4f7f5bb399e585b112265f0515d5e4f91ada625c76d7e357f3f0d7afe641e"
    sha256 arm64_sequoia:     "41fea020e5f3ab7ec88bf5afe69658ce3a044dde73a2243aa51637921675f360"
    sha256 arm64_linux:       "1c3e190b046ee9cc1ac885d99ffe79e02c9bd3dfa3f0be82b0603009cd462c45"
    sha256 x86_64_linux:      "8fc9fe74ca2655db7b378310039264c8d6ac0477c4352325e243a47fde028554"
  end

  depends_on "pkgconf" => :build

  depends_on "glib"

  uses_from_macos "curl"
  uses_from_macos "ncurses"

  on_macos do
    depends_on "gettext"
  end

  deny_network_access!

  def install
    inreplace "src/Makefile.in", "chmod", "true"
    inreplace "auxbuild/ltmain.sh", "need_relink=yes", "need_relink=no"
    inreplace "src/plugins/Makefile.in", "LIBADD =", "LIBADD = -module -avoid-version"

    system "./configure", "--disable-gui-client",
                          "--disable-gui-server",
                          "--enable-plugins",
                          "--enable-networking",
                          "--mandir=#{man}",
                          *std_configure_args
    system "make", "install", "chgrp=true"
  end

  test do
    system bin/"dopewars", "-v"
  end
end
