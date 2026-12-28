class SofiaSip < Formula
  desc "SIP User-Agent library"
  homepage "https://sofia-sip.sourceforge.net/"
  url "https://github.com/freeswitch/sofia-sip/archive/refs/tags/v1.13.20.tar.gz"
  sha256 "151d990e3e289825421fe1d75287b3f1c9be162bda448cb591b563c34b6a6096"
  license "LGPL-2.1-or-later"
  compatibility_version 1

  bottle do
    manifest_sha256 "7a06b8ef709667f68242fe0233bf874d4e016c2fff8d82574fe09c4539365df3"
    sha256 cellar: :any, arm64_golden_gate: "de4edd82d46322d18daa0b3e68f293d7e70b11f8fb1eb7bc09dd0cd2a05225d2"
    sha256 cellar: :any, arm64_tahoe:       "d4f96185182d19a2bfb71f9ffd28ff34df2f7508452dc5091757768febebd973"
    sha256 cellar: :any, arm64_sequoia:     "572c6dd0e61b4ce0086371955dcbb61997e0b6f239498d5dae13e956f24673c4"
    sha256 cellar: :any, arm64_linux:       "bd268c81479ad10df21be89ec12deaaef8b1e4df903db1a017ba4008f63ef3b6"
    sha256 cellar: :any, x86_64_linux:      "6e85cd6266e612fefa7bcf653a9113cd82f5639c07966e7383044c52878670d6"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build
  depends_on "pkgconf" => :build

  depends_on "glib"
  depends_on "openssl@4"

  on_macos do
    depends_on "gettext"
  end

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    system "./bootstrap.sh"
    system "./configure", "--disable-silent-rules", *std_configure_args
    system "make", "install"
  end

  test do
    system bin/"localinfo"
    system bin/"sip-date"
  end
end
