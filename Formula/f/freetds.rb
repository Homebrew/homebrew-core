class Freetds < Formula
  desc "Libraries to talk to Microsoft SQL Server and Sybase databases"
  homepage "https://www.freetds.org/"
  url "https://www.freetds.org/files/stable/freetds-1.6.3.tar.bz2"
  sha256 "6024d5b8800fffc37dea0ef9ae7cc822ec3f8071cfb799a24ae9e77a8aa6b68a"
  license "GPL-2.0-or-later"
  compatibility_version 1

  livecheck do
    url "https://www.freetds.org/files/stable/"
    regex(/href=.*?freetds[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "18f46528629e610c18ff036e11ac7d9d7b0bf920b2e5b9102688b33f1cef384c"
    sha256 arm64_golden_gate: "58f7c02c7fa7fbdc3abe6d60f8bf67684c1f631f3f7d4a48c5ba743f84040ba1"
    sha256 arm64_tahoe:       "1eb6695d719ce8af300a712b64ce92c07e9555801901fabebae679cbc9b56f79"
    sha256 arm64_sequoia:     "9337ba289a45d49a4f1af05ab6662277351f2e842043692b2a1a277a6df2b66f"
    sha256 arm64_linux:       "6c5875c4c2de3ff95f6160596284ad6e8267aaabc61bf5caeaebd20894112486"
    sha256 x86_64_linux:      "bbb3a5c59cd18e9f97ba906f3cce034852c8502822613dfae9922366306ffb2d"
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
