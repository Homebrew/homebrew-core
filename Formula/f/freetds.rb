class Freetds < Formula
  desc "Libraries to talk to Microsoft SQL Server and Sybase databases"
  homepage "https://www.freetds.org/"
  url "https://www.freetds.org/files/stable/freetds-1.6.6.tar.bz2"
  sha256 "140a5c491fef8f4682f60454a16e8f316f73b064a27f6051f5321e4b6a7f0406"
  license "GPL-2.0-or-later"
  compatibility_version 1

  livecheck do
    url "https://www.freetds.org/files/stable/"
    regex(/href=.*?freetds[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "826c4c8c2be58107460f55d50c7e61e29b733fbf0c0e709731a9edd15f0bba1b"
    sha256 arm64_golden_gate: "932c48d1db1ca0808f97a0b5e7589a856266c766b3f5ccd1d8efce9a9b8a001a"
    sha256 arm64_tahoe:       "829e3df3382134a218031eef935ceb12596d7e4891f1d3e7adac3583bd797117"
    sha256 arm64_sequoia:     "9cd89d3e6263ddbe58de705f34a8ebf4b78a13a649e27c3bca955d29ca4919e6"
    sha256 arm64_linux:       "a56464bf2349bc72b96086b41b5ea135921d78fb59c138f9a33950bfefb68eb7"
    sha256 x86_64_linux:      "084ad70daa624634a846fb46e5b7024828dd9efa7d897ba8621c5e3e3ae26606"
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
