class Freetds < Formula
  desc "Libraries to talk to Microsoft SQL Server and Sybase databases"
  homepage "https://www.freetds.org/"
  url "https://www.freetds.org/files/stable/freetds-1.6.2.tar.bz2"
  sha256 "976f3bd937efe6a2cf6f93dac97256361e65c7749da2592ee01d6d44f270928a"
  license "GPL-2.0-or-later"
  compatibility_version 1

  livecheck do
    url "https://www.freetds.org/files/stable/"
    regex(/href=.*?freetds[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "0906b693c6aac752f3b0f95aa61445a1d0149710fb90bbbb9d6da55da4f19318"
    sha256 arm64_golden_gate: "0a1d2d4dbac0a2363fb71873c05952bdef8c71a7f8b96926268b7999a2cdf5f1"
    sha256 arm64_tahoe:       "122b710f58accf03e44a83235d6c5bab00b2c58f3263ccca0135f30fe7f2cca9"
    sha256 arm64_sequoia:     "39f3be4da1fd4a2fae6c5d767067bc0b951f5540cf87c79022eef218518992e8"
    sha256 arm64_linux:       "94f26534d3617c280700af9948423f52ad2865eee1700ae0b44cdd1eaf4443d5"
    sha256 x86_64_linux:      "3b3cf6c7ffcf3bb3c9d48c65af9cc31e15eaae5bef1ac55d860af8cbd20b9e34"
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
