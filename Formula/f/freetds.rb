class Freetds < Formula
  desc "Libraries to talk to Microsoft SQL Server and Sybase databases"
  homepage "https://www.freetds.org/"
  url "https://www.freetds.org/files/stable/freetds-1.6.4.tar.bz2"
  sha256 "653b660f9412963413172a10bd2c4189f1917aa4cbeafae9d30cb23cc4fa8465"
  license "GPL-2.0-or-later"
  compatibility_version 1

  livecheck do
    url "https://www.freetds.org/files/stable/"
    regex(/href=.*?freetds[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "15a31da4f9b192b3e3432df9a5a2b34367c1061f29194ff7564f44caaab26696"
    sha256 arm64_golden_gate: "ac14565a5c06bb2a301f4a886edf11dee139262a48293a872f352a88beea85d5"
    sha256 arm64_tahoe:       "25ddd418c57f9252cebbb1492f02f36ece4183793b62a90e43a88fddd19e1759"
    sha256 arm64_sequoia:     "24469c6fe4dab118c12d0cfc9ab4573747178251ff9e7e3f835ab2fcd057db5b"
    sha256 arm64_linux:       "9e68006d61f6ddb622055ff7d45c04b5504598ab46c9c864cead6b26867a4b58"
    sha256 x86_64_linux:      "ea5a2eead8cdbb96442f23d12635fa5f2a1bb999e7bfa7fbcc35426df557a9b2"
  end

  head do
    url "https://github.com/FreeTDS/freetds.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "gettext" => :build
    depends_on "libtool" => :build
  end

  depends_on "pkgconf" => :build
  depends_on "openssl@4"
  depends_on "unixodbc"

  uses_from_macos "krb5"

  on_linux do
    depends_on "readline"
  end

  deny_network_access!

  def install
    openssl_prefix = dep("openssl").opt_prefix
    args = %W[
      --prefix=#{prefix}
      --with-tdsver=7.3
      --mandir=#{man}
      --sysconfdir=#{etc}
      --with-unixodbc=#{formula_opt_prefix("unixodbc")}
      --with-openssl=#{openssl_prefix}
      --enable-sybase-compat
      --enable-krb5
      --enable-odbc-wide
    ]

    configure = build.head? ? "./autogen.sh" : "./configure"
    system configure, *args
    system "make"
    ENV.deparallelize # Or fails to install on multi-core machines
    system "make", "install"
  end

  test do
    system bin/"tsql", "-C"
  end
end
