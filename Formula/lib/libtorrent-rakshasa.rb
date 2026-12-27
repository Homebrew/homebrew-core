class LibtorrentRakshasa < Formula
  desc "BitTorrent library with a focus on high performance"
  homepage "https://github.com/rakshasa/libtorrent"
  url "https://github.com/rakshasa/libtorrent/archive/refs/tags/v0.16.32.tar.gz"
  sha256 "a49cbb1178dbfbceebbefb49a7a9a9a0eeef805b29d05513222c24d9652e2cab"
  license "GPL-2.0-or-later"
  compatibility_version 1

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "f2a507ce0c8e4d0b4b4d8c92ca38886305b20a7677dd8d8566fb2afea1311d4c"
    sha256 cellar: :any, arm64_golden_gate: "1612b86a87307e9ef8b68393b94329a091de2d7c2b020bf59a2b6d2eb2a1adf1"
    sha256 cellar: :any, arm64_tahoe:       "c2409bd72b0b7ae34921eec2d564f78c30ecbf75d3567e68dbe59951d95ec8ff"
    sha256 cellar: :any, arm64_sequoia:     "d24e62217dafaa257b24636a3a02c1c1cefbd9596dbef9548f9c49988f00b81b"
    sha256 cellar: :any, arm64_linux:       "71d07cb85cc0fe9848b522c8b945a090394ee5f14b5b0dda24ad57d8bc472391"
    sha256 cellar: :any, x86_64_linux:      "775b71ce2f355d8520d3fd74d576f2cd5a949c129ef841fca370705044905666"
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
