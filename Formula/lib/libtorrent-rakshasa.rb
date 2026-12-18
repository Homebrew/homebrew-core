class LibtorrentRakshasa < Formula
  desc "BitTorrent library with a focus on high performance"
  homepage "https://github.com/rakshasa/libtorrent"
  url "https://github.com/rakshasa/libtorrent/archive/refs/tags/v0.16.30.tar.gz"
  sha256 "21df14231c433ad8c8191b9aab62f51072aa733ff9b47d8af17a2760a685eb38"
  license "GPL-2.0-or-later"
  compatibility_version 1

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "d80c59583bd57b2ad002325b896574eb216b9ac7ba72f5e3f36db8c1df48d1f3"
    sha256 cellar: :any, arm64_golden_gate: "6b351c462fa566fb4a4c021149e374270fba7ae4802bc3ea7c4c91b7fa6e674b"
    sha256 cellar: :any, arm64_tahoe:       "96123ace0e4c232484766b88b504308df4a0b7a6a419ca02b8bd62f6eee691ff"
    sha256 cellar: :any, arm64_sequoia:     "c6ccdfc05d317b6dd5c7eafedcc7c9effaa6152ede55f6a91837865bff2ee88e"
    sha256 cellar: :any, arm64_linux:       "e158cd5846327f89e2b6f973be0c5f812c7f3f79e3befbbf6ac6bf64729420e8"
    sha256 cellar: :any, x86_64_linux:      "22f7937e6c9d5362b9bf7a6f2bec71f7cb1b252bd93a74256e97c9e97d546a5e"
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
