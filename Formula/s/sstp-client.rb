class SstpClient < Formula
  desc "SSTP (Microsoft's Remote Access Solution for PPP over SSL) client"
  homepage "https://gitlab.com/sstp-project/sstp-client"
  url "https://gitlab.com/sstp-project/sstp-client/-/releases/1.0.21/downloads/dist-gzip/sstp-client-1.0.21.tar.gz"
  sha256 "2011b1f1b5c65476280caff6876175678c17a7ae79fa3b92e4197570ab0b35b1"
  license "GPL-2.0-or-later"
  version_scheme 1
  head "https://gitlab.com/sstp-project/sstp-client.git", branch: "master"

  bottle do
    manifest_sha256 "d3780488abd0f2e99bf719782e33040ee359ce173f9cc7367910bb1dc0ea4394"
    sha256 arm64_golden_gate: "4eee3d36b131fe0e40ea50de49deab2d679afb6b10a920dc853a3863f432996f"
    sha256 arm64_tahoe:       "6e3051de8c12c66ef804f62ed0a41bd3ed39238b26583079fdffd0801667dd4f"
    sha256 arm64_sequoia:     "a2888685823ef9d57a79d9bd9c7433cad2c4c4d7386117245ce1149bcfef5b9f"
    sha256 arm64_linux:       "5622bc3d6c01ca002f6cafb7896b7f6bea34ac2d7b475c4482ce2495bee3a629"
    sha256 x86_64_linux:      "e1efeefe8a8a227f5493cdd097e34fa1f946d8acb0569632718150b96a7a05f3"
  end

  depends_on "pkgconf" => :build
  depends_on "libevent"
  depends_on "openssl@4"

  deny_network_access!

  def install
    system "./configure", "--disable-silent-rules",
                          "--disable-ppp-plugin",
                          "--with-runtime-dir=#{var}/run/sstpc",
                          *std_configure_args
    system "make", "install"

    # Create a directory needed by sstpc for privilege separation
    (var/"run/sstpc").mkpath
  end

  def caveats
    <<~EOS
      sstpc reads PPP configuration options from /etc/ppp/options. If this file
      does not exist yet, type the following command to create it:

      sudo touch /etc/ppp/options
    EOS
  end

  test do
    system sbin/"sstpc", "--version"
  end
end
