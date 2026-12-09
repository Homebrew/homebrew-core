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
    manifest_sha256 "75b1d8cd9ccec18934232fedc38f5a9621493bff78020b3e99ea770fc0f217cf"
    sha256 arm64_golden_gate: "3af8451709bca6d27135e3f435a7420490b1ca9de92016aef4d01f1b8b57e8ca"
    sha256 arm64_tahoe:       "9dbab171382096f500fba7aad19f6711b1a5b5ec915c4d1cedf882e0c52b032e"
    sha256 arm64_sequoia:     "83fc510e9bba32071c958e9e46b443873e66b493ee4707aa3426646c32e28111"
    sha256 arm64_linux:       "2045911228c942614054888165d4e07a8f1a82eea6c817becd8499d755f8f86a"
    sha256 x86_64_linux:      "3fbed477b770c19656e4e20f94f1b4c91bf2e2938015878d82efd54276886b33"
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
