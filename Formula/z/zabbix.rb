class Zabbix < Formula
  desc "Availability and monitoring solution"
  homepage "https://www.zabbix.com/"
  url "https://cdn.zabbix.com/zabbix/sources/stable/8.0/zabbix-8.0.1.tar.gz"
  sha256 "0e4f5255ea8b7a46898e066d4eb0b4b8c32709de6ac4d60584085b748e953d23"
  license "AGPL-3.0-only"
  head "https://github.com/zabbix/zabbix.git", branch: "master"

  livecheck do
    url "https://www.zabbix.com/download_sources"
    regex(/href=.*?zabbix[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "bd0ca724b91112b6000426a565958eb9113c7b5dd542d73a78e8082a5461fe87"
    sha256 arm64_golden_gate: "a093a4e4125c7b6c011fc395737fab29557cffd4e69ec5c11a17186233a1f1ef"
    sha256 arm64_tahoe:       "1d0ec36dd4148430cafdf62055f9f6a1108bbfe972de20c18f132629c61cb2a8"
    sha256 arm64_sequoia:     "38d2950293dd50468746a95055692d9e84ba3f631e0ea7442be6ba842f835bbc"
    sha256 arm64_linux:       "383bf693ffdd3185ee13aa052a2df812d0a8a25a7fe83d9ca45759f5ca184b89"
    sha256 x86_64_linux:      "7d0dbc50c3838086001fd37fb4e4df8dd582b124235663ef809a0ea9365fd25a"
  end

  depends_on "pkgconf" => :build
  depends_on "openssl@4"
  depends_on "pcre2"

  deny_network_access!

  def install
    openssl_prefix = dep("openssl").opt_prefix
    args = %W[
      --enable-agent
      --enable-ipv6
      --with-libpcre2
      --sysconfdir=#{pkgetc}
      --with-openssl=#{openssl_prefix}
    ]

    if OS.mac?
      sdk = MacOS::CLT.installed? ? "" : MacOS.sdk_path
      args << "--with-iconv=#{sdk}/usr"
    end

    system "./configure", *args, *std_configure_args
    system "make", "install"
  end

  test do
    system sbin/"zabbix_agentd", "--print"
  end
end
