class Goaccess < Formula
  desc "Log analyzer and interactive viewer for the Apache Webserver"
  homepage "https://goaccess.io/"
  url "https://tar.goaccess.io/goaccess-1.13.1.tar.gz"
  sha256 "52d4ccaecba4d17342f5c2eb7a89f1ba23b3218289d79f598497d0b36feeeaaf"
  license "MIT"

  livecheck do
    url "https://goaccess.io/download"
    regex(/href=.*?goaccess[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "91563d649e7c05ea0562571a6fbae02c4df2daa53178ab7b250b885a15c1de1a"
    sha256 arm64_golden_gate: "a6e2bdbe0965e235ddb7e922b83b714975d92430cc7106e18dc7e0ae6acce912"
    sha256 arm64_tahoe:       "94f50b8bb1e17307472cdb592b0cc0b8fc14309b8c2a41edf35b773dd676a2f7"
    sha256 arm64_sequoia:     "afade93aba866333de2d358f808b60ef3cb1e441fcb3c56751893330f347d5ff"
    sha256 arm64_linux:       "3b6de446725d92e943a3b6e4a85b0d3d2c779e0b773dadcee923db2acc929e0a"
    sha256 x86_64_linux:      "5f6331ca40905c3e42bd352bc0cf09fdab1806c497a6167218c5bcfffbe5346d"
  end

  head do
    url "https://github.com/allinurl/goaccess.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "gettext" => :build
  end

  depends_on "libmaxminddb"

  uses_from_macos "ncurses"

  on_macos do
    depends_on "gettext"
  end

  deny_network_access!

  def install
    args = %w[
      --enable-utf8
      --enable-geoip=mmdb
    ]

    system "autoreconf", "--force", "--install", "--verbose" if build.head?
    system "./configure", *args, *std_configure_args
    system "make", "install"
  end

  test do
    (testpath/"access.log").write(
      '127.0.0.1 - - [04/May/2015:15:48:17 +0200] "GET / HTTP/1.1" 200 612 "-" ' \
      '"Mozilla/5.0 (Macintosh; Intel Mac OS X 10_10_3) ' \
      'AppleWebKit/537.36 (KHTML, like Gecko) Chrome/42.0.2311.135 Safari/537.36"',
    )

    output = shell_output(
      "#{bin}/goaccess --time-format=%T --date-format=%d/%b/%Y " \
      "--log-format='%h %^[%d:%t %^] \"%r\" %s %b \"%R\" \"%u\"' " \
      "-f access.log -o json 2>/dev/null",
    )

    assert_equal "Chrome", JSON.parse(output)["browsers"]["data"].first["data"]
  end
end
