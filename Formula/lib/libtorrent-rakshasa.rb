class LibtorrentRakshasa < Formula
  desc "BitTorrent library with a focus on high performance"
  homepage "https://github.com/rakshasa/libtorrent"
  url "https://github.com/rakshasa/libtorrent/archive/refs/tags/v0.16.31.tar.gz"
  sha256 "d679ca5bc3566adb1c12a96e800a23a173223e297e9b484f7184a0d341ae3ce4"
  license "GPL-2.0-or-later"
  compatibility_version 1

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "24b0194fb4a5644c39643d5911a0815abab98463aab6760a4ba2cc116e45622b"
    sha256 cellar: :any, arm64_golden_gate: "a2e2359cafea83ed85e256d1331a3d3a7dd54138514452b0257539fe39f915b2"
    sha256 cellar: :any, arm64_tahoe:       "1c7fa507ed262a10df7ad97f971921af6839ce40027001aaef831bceada7a382"
    sha256 cellar: :any, arm64_sequoia:     "853357f2c1b01fee148be01effa16ff7c424f4fb785aaeaf333e8e31e1cae66a"
    sha256 cellar: :any, arm64_linux:       "556d2a123c732b35ed4683f3429c2925b2051db234550788a03ceb479ce5a737"
    sha256 cellar: :any, x86_64_linux:      "b51e570346fd1a8d06e7a0fad247b2a46443d34890c6a42c56a5761b93a00fda"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build
  depends_on "pkgconf" => :build
  depends_on "openssl@4"

  uses_from_macos "curl"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  conflicts_with "libtorrent-rasterbar", because: "both use the same libname"

  deny_network_access!

  def install
    system "autoreconf", "--force", "--install", "--verbose"
    system "./configure", "--disable-silent-rules", *std_configure_args
    system "make"
    system "make", "install"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <iostream>
      #include <torrent/runtime/runtime.h>
      int main(void)
      {
        std::cout << torrent::runtime::version() << std::endl;
        return 0;
      }
    CPP
    system ENV.cxx, "-std=c++17", "test.cpp", "-o", "test", "-L#{lib}", "-ltorrent"
    assert_match version.to_s, shell_output("./test").strip
  end
end
