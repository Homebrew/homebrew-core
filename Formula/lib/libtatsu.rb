class Libtatsu < Formula
  desc "Library handling the communication with Apple's Tatsu Signing Server (TSS)"
  homepage "https://libimobiledevice.org/"
  url "https://github.com/libimobiledevice/libtatsu/releases/download/1.2.0/libtatsu-1.2.0.tar.bz2"
  sha256 "db7aa8129d942ab176391eb8e175f7bf514fedf738adf7a757e85025bbf28796"
  license "LGPL-2.1-or-later"
  compatibility_version 1
  head "https://github.com/libimobiledevice/libtatsu.git", branch: "master"

  bottle do
    manifest_sha256 "4e298c8c850ad285e5e287e3cd7e076d26cc2aa53eb390a515497c883eefd69b"
    sha256 cellar: :any, arm64_golden_gate: "a197b2d100891a3f95a92c01d622a6b4496343a92062ea20dc64a226a6e43dfa"
    sha256 cellar: :any, arm64_tahoe:       "bb46fc1094a0b88f1d0c5eae24ae937dbcfb34e8f5c4a39646ae03a94e4fa9c1"
    sha256 cellar: :any, arm64_sequoia:     "d2241749ccbdb19ca1bbd9c183fead1431007a8a66251ac219447121709fe56a"
    sha256 cellar: :any, arm64_linux:       "77fa43de13dff5fffbc616a91e1ea5c0f05effcc8eb4dabeb359169a876422f1"
    sha256 cellar: :any, x86_64_linux:      "977115fbbdd2a2847a5ed03280e4effe31076e1c33dcfe6bd53b292836b05e23"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build
  depends_on "pkgconf" => :build
  depends_on "libplist"

  uses_from_macos "curl"

  deny_network_access!

  def install
    configure = build.head? ? "./autogen.sh" : "./configure"
    system configure, "--disable-silent-rules", *std_configure_args
    system "make", "install"
  end

  test do
    (testpath/"test.c").write <<~C
      #include "libtatsu/tss.h"

      int main(int argc, char* argv[]) {
        tss_set_debug_level(0);
        return 0;
      }
    C
    system ENV.cc, "test.c", "-L#{lib}", "-ltatsu", "-o", "test"
    system "./test"
  end
end
