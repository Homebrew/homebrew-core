class Freetds < Formula
  desc "Libraries to talk to Microsoft SQL Server and Sybase databases"
  homepage "https://www.freetds.org/"
  url "https://www.freetds.org/files/stable/freetds-1.6.7.tar.bz2"
  sha256 "10a76d073545dba7d9e665d3f78080ae43e317d6034a1717549c9bf10a623e42"
  license "GPL-2.0-or-later"
  compatibility_version 1

  livecheck do
    url "https://www.freetds.org/files/stable/"
    regex(/href=.*?freetds[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "7b8d7165f285ffbe358c1f26245a7b72f7fcecac5832bd32e23488a7f6e3238a"
    sha256 arm64_golden_gate: "4543c1ce479893cf734a2cfa4d5503f6cfe1cc5c9bddff6e77722199b48f59c1"
    sha256 arm64_tahoe:       "f2a86d440d1d06d287772e01052c9c7e7f4994268efcf9f3a8e5832797baffad"
    sha256 arm64_sequoia:     "7f83594ebc99445e9edcbcb902d1338643c88502605c9d31dd226d5bf1aa935f"
    sha256 arm64_linux:       "5ee4c72f6f83dc3b22f7f01b7673e7df9f8f914c0b12925d5f11ebfb527c9c04"
    sha256 x86_64_linux:      "77981c1d4dc74452ad899f3c453cbef623046196f8598456aeb0be17501bd8bb"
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
