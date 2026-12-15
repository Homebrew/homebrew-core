class Freetds < Formula
  desc "Libraries to talk to Microsoft SQL Server and Sybase databases"
  homepage "https://www.freetds.org/"
  url "https://www.freetds.org/files/stable/freetds-1.6.5.tar.bz2"
  sha256 "503b357ccc3fd7ed1531c0b658f92d248e54906098eeab6f3f231adab1c232d5"
  license "GPL-2.0-or-later"
  compatibility_version 1

  livecheck do
    url "https://www.freetds.org/files/stable/"
    regex(/href=.*?freetds[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "b655d3c8a0efcdbdeca2c0f354560047ea907a51d938f5fc0e5dbdb71210558f"
    sha256 arm64_golden_gate: "593cacdcc9cabe0b1281998b14dda8503c1a231592ddc8cbd48d6723b22d155e"
    sha256 arm64_tahoe:       "8e4a7ee36270d4938ea4522b9678b4fac8b7df81a79eeae59aff4c972d3943fb"
    sha256 arm64_sequoia:     "6f07ba6fc5efd7bc34603a09566052d9803f4f6a9c6f14d82e27929e47092316"
    sha256 arm64_linux:       "3c60b30277a0961bb99bbb2b5e942c0c38c044bca4908c43f4b409648989d277"
    sha256 x86_64_linux:      "cdfb28c0079bde1b467902e2a3b885d2cb2b4e00a50237dacce30fed9aaabd08"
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
