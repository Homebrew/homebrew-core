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
    manifest_sha256 "6180c3f842a3e2a0b99d512476041627766b6b2538159b5a2b0faaf80a41edae"
    sha256 arm64_golden_gate: "382f5ebbb35a2edaa81796d92d740e1a31de29c2cb6d98923c13f80ea507b4d0"
    sha256 arm64_tahoe:       "e516f9362fa35bebce94d23d7020757fcc72adc18a5cd0a86f42cac9215d51af"
    sha256 arm64_sequoia:     "c2428113f577c5f05c36521f08eb0edeb2c545d6bcd17154a45090f87ac9b224"
    sha256 arm64_linux:       "a591a8c24a3fa6c596fca84dcb9a66af5584ac43ef299df53665d2e53b2c7367"
    sha256 x86_64_linux:      "42639753390fa807d2b421619b95cf02423dcd9d2889e4c7a3483747f4317103"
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
