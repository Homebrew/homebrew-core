class Nfdump < Formula
  desc "Tools to collect and process netflow data on the command-line"
  homepage "https://github.com/phaag/nfdump"
  url "https://github.com/phaag/nfdump/archive/refs/tags/v1.8.1.tar.gz"
  sha256 "99693a604015587c2dc38422f32338299b6fa3286d424b5d7610367d6f69180b"
  license "BSD-3-Clause"
  head "https://github.com/phaag/nfdump.git", branch: "master"

  bottle do
    manifest_sha256 "fbf9927398047a0ef2021beae5b4d2c903197a6269e42cfd72a63d2afa3e261e"
    sha256 arm64_golden_gate: "c403d550658b6867bf2aa3230244697fd597382202fe57a163df940e733f3edf"
    sha256 arm64_tahoe:       "d07fdc6a5f6d813d1ab671d1c2f13fb10014fff9af319b3b46ed410610c080c8"
    sha256 arm64_sequoia:     "c17497d383ed646701383dd7b7ab280e523668e1d532dd0c613110bb2b9fb6d8"
    sha256 arm64_linux:       "042aa0ab00993ea57d870f7e6035d6b3470d3f0fda8b27b9ab6ca834f26df7fd"
    sha256 x86_64_linux:      "9673ff1ae743c97358148fc91faa294ccddfe1b4ec9a822beaad17409ac19694"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build
  depends_on "pkgconf" => :build
  depends_on "pcre2"

  uses_from_macos "bison" => :build
  uses_from_macos "flex" => :build
  uses_from_macos "bzip2"
  uses_from_macos "libpcap"

  on_linux do
    depends_on "libbsd"
  end

  allow_network_access! :test

  def install
    system "./autogen.sh"
    system "./configure", "--enable-readpcap", "LEXLIB=", *std_configure_args
    system "make", "install"
  end

  test do
    system bin/"nfdump", "-Z", "host 8.8.8.8"
  end
end
