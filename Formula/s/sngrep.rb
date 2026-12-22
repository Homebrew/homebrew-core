class Sngrep < Formula
  desc "Command-line tool for displaying SIP calls message flows"
  homepage "https://github.com/irontec/sngrep"
  url "https://github.com/irontec/sngrep/releases/download/v1.10.1/sngrep-1.10.1.tar.gz"
  sha256 "ea7c0d19a9a9bc43f475483680142cd63696cc387130a3edbe47e725c112487f"
  license "GPL-3.0-or-later" => { with: "cryptsetup-OpenSSL-exception" }
  revision 1

  bottle do
    manifest_sha256 "a0bb710ff2e829ad52dc4ed6f6da0bf793ecefc395a8a6cc27e8818b525e396b"
    sha256 cellar: :any, arm64_golden_gate: "da2f8119d562e1399510c1d1f661eeec686d2dd6095ce598f5e5d646e2d3afba"
    sha256 cellar: :any, arm64_tahoe:       "638928d372adf29556bb21a47f4e4c7f50ce0d7468d546e2a8218bf880d52c78"
    sha256 cellar: :any, arm64_sequoia:     "3185017d6af7195b85b079d78b2148807b5ae4bc3bd48aaa632947d5934c23f7"
    sha256 cellar: :any, arm64_linux:       "a398e4342aa8128df2639b85405f6a1c32d9e4c127677662a7e7da20830d3e86"
    sha256 cellar: :any, x86_64_linux:      "bc21c2ae32ad0a30331f839e4680b37c8e458aa3338cd277076d4216a86b2390"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "pkgconf" => :build

  depends_on "ncurses"
  depends_on "openssl@4"

  uses_from_macos "libpcap"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    ENV.append_to_cflags "-I#{formula_opt_include("ncurses")}/ncursesw" if OS.linux?

    system "./bootstrap.sh"
    system "./configure", "--disable-silent-rules",
                          "--with-openssl",
                          "--with-zlib",
                          *std_configure_args
    system "make", "install"
  end

  test do
    system bin/"sngrep", "-NI", test_fixtures("test.pcap")

    cp test_fixtures("test.pcap"), testpath
    system "gzip", "test.pcap"
    system bin/"sngrep", "-NI", "test.pcap.gz"
  end
end
