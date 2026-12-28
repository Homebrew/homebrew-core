class XmlrpcC < Formula
  desc "Lightweight RPC library (based on XML and HTTP)"
  homepage "https://xmlrpc-c.sourceforge.io/"
  url "https://downloads.sourceforge.net/project/xmlrpc-c/Xmlrpc-c%20Super%20Stable/1.64.05/xmlrpc-c-1.64.05.tgz"
  sha256 "8ff3a586a6b2192240c991d397be9e234ecafcf670130c33a4546766d262b157"
  license "BSD-3-Clause"
  compatibility_version 1

  bottle do
    manifest_sha256 "13a01b762dae2da1a4b31183437f6165a263d1ac6fd56dbbf108054aec9fddf9"
    sha256 cellar: :any, arm64_golden_gate: "5b72789d8779800112813febc9ed283e114f19e18ffdca297e80be8292f5f07d"
    sha256 cellar: :any, arm64_tahoe:       "0929b9cb8e6d495d9a8ab189ba9b1238ef195de50d44c1e34fb75f97145f7aca"
    sha256 cellar: :any, arm64_sequoia:     "83a575f110721ad360a3baf2b2c0ad3551b80b9615604410440c0db548b39d01"
    sha256 cellar: :any, arm64_linux:       "48fdb131a8d56840624c564757401defded8bfccd8345f8e43d60e942d22b506"
    sha256 cellar: :any, x86_64_linux:      "d707c780b20766cb0b5f94018d78231f42a4ca19bb3ac51ba43e5d8071ef2715"
  end

  depends_on "pkgconf" => :build
  depends_on "openssl@4"

  uses_from_macos "curl"
  uses_from_macos "libxml2"

  deny_network_access!

  def install
    # Fix compile with newer Clang
    ENV.append_to_cflags "-Wno-implicit-function-declaration" if DevelopmentTools.clang_build_version >= 1403

    ENV.deparallelize
    # --enable-libxml2-backend to lose some weight and not statically link in expat
    system "./configure", "--enable-libxml2-backend", *std_configure_args
    # xmlrpc-config.h cannot be found if only calling make install
    system "make"
    system "make", "install"
  end

  test do
    system bin/"xmlrpc-c-config", "--features"
  end
end
