class LibtorrentRakshasa < Formula
  desc "BitTorrent library with a focus on high performance"
  homepage "https://github.com/rakshasa/libtorrent"
  url "https://github.com/rakshasa/libtorrent/archive/refs/tags/v0.16.33.tar.gz"
  sha256 "25e0f2eec3c81a514a8488f93492c74bbd5241d0ff80f3d1ed81bbae085b5175"
  license "GPL-2.0-or-later"
  compatibility_version 1

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "3d4cad09166d670373aff87f6ad462b1828bfa81857b335e548bb25c3a7f67b5"
    sha256 cellar: :any, arm64_golden_gate: "649d1af368f5eaf390052205a0ec5d9e71d27860bb27268a40f62fbd6620b694"
    sha256 cellar: :any, arm64_tahoe:       "f1b9016ce95c0773706e52d6ac7cfea72374e9648bdc0f5a163e3ee917469079"
    sha256 cellar: :any, arm64_sequoia:     "48168a48ee313e081dbc30d1b8111fe789af84e915a1cb4387affa4558faa9f1"
    sha256 cellar: :any, arm64_linux:       "f5605e5f2dc4d62bf30ec81fda6bc26c819a8b95eafd63aa97956f9b43d9fd02"
    sha256 cellar: :any, x86_64_linux:      "170baad0a70d9477f950634e64261336d72a4859548afae12c3444fb40cf2193"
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
