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
    manifest_sha256 "1675e0fb46acb73d8a0f85ab9f504a5e25d20435658d9629661e25e170367dc5"
    sha256 arm64_golden_gate: "66c64f018680313ad9758dc56ff73d8f9767a9c22a454b80397fc923eed71eaa"
    sha256 arm64_tahoe:       "78290245830cad1a1c0cb46746c990027fb68df669f44f5c1779105428fe11f0"
    sha256 arm64_sequoia:     "b69648df4014f490ca81587814fd3835d5455c40de329179a95dd256f2e9c426"
    sha256 arm64_linux:       "485ff238c66309794a5f9a6192d290f1b9e8e4b2ed1840f275d502f7b8097422"
    sha256 x86_64_linux:      "0153eae97a720d00d3a74f7667fdf0c8a9b2930e99aa38d1d3fdd651492b30c3"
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
