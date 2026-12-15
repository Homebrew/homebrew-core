class Pdns < Formula
  desc "Authoritative nameserver"
  homepage "https://www.powerdns.com"
  url "https://downloads.powerdns.com/releases/pdns-5.1.8.tar.bz2"
  sha256 "c3c779c8c46fa2957e59508ba324eebcb04bed6b3b617f67421171d3a2cf4ff5"
  license "GPL-2.0-or-later"
  revision 1

  # The first-party download page (https://www.powerdns.com/downloads) isn't
  # always updated for newer versions, so for now we have to check the
  # directory listing page where `stable` tarballs are found. We should switch
  # back to checking the download page if/when it is reliably updated with each
  # release, as it doesn't have to transfer nearly as much data.
  livecheck do
    url "https://downloads.powerdns.com/releases/"
    regex(/href=.*?pdns[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "547b2e290bd92276d247b5fb55862a44ba2a40a50c3e953efdfdd51b447f9586"
    sha256 arm64_golden_gate: "f792eb8daa99fe5323a072e8155fec63b47f3216d8457a94bff320ad9b6b90a8"
    sha256 arm64_tahoe:       "7575216b6625497d29c6cd175fbf6512659838815996727695d40f5c88872ded"
    sha256 arm64_sequoia:     "310eea6732e87b0eb78790e109e6bcb1f46d597f0bd7fd15fb5fb3e5e3c61b64"
    sha256 arm64_linux:       "3697f79181b40bf91ceb0a14c74f9ce7653db81de3ab376928c0d5c9de3ac58a"
    sha256 x86_64_linux:      "46b85da81956e37dea544b5119f0966a8af1d60f8d8acda30400fbfa5a907fdd"
  end

  head do
    url "https://github.com/powerdns/pdns.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "libtool"  => :build
    depends_on "ragel"
  end

  depends_on "pkgconf" => :build
  depends_on "boost"
  depends_on "lua"
  depends_on "openssl@4"
  depends_on "sqlite"

  uses_from_macos "curl"

  deny_network_access!

  def install
    openssl_prefix = dep("openssl").opt_prefix
    args = %W[
      --prefix=#{prefix}
      --sysconfdir=#{etc}/powerdns
      --with-lua
      --with-libcrypto=#{openssl_prefix}
      --with-sqlite3
      --with-modules=gsqlite3
    ]

    system "./bootstrap" if build.head?
    system "./configure", *args
    system "make", "install"
  end

  service do
    run opt_sbin/"pdns_server"
    keep_alive true
  end

  test do
    output = shell_output("#{sbin}/pdns_server --version 2>&1")
    assert_match "PowerDNS Authoritative Server #{version}", output
  end
end
