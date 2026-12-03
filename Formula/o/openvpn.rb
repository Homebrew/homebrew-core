class Openvpn < Formula
  desc "SSL/TLS VPN implementing OSI layer 2 or 3 secure network extension"
  homepage "https://openvpn.net/community/"
  url "https://swupdate.openvpn.net/community/releases/openvpn-2.7.10.tar.gz"
  mirror "https://build.openvpn.net/downloads/releases/openvpn-2.7.10.tar.gz"
  sha256 "0584613ade97a5ab67bf3e7b99feaaf6a70d50f8a2600a66cc32ed2458d64d63"
  license "GPL-2.0-only" => { with: "openvpn-openssl-exception" }
  compatibility_version 1

  livecheck do
    url "https://openvpn.net/community-downloads/"
    regex(/href=.*?openvpn[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "ac66e8966d954353013aa35876d3d5e28372a3d6722efbc3685c319308e85073"
    sha256 arm64_golden_gate: "eccaa0e2ccf0f11b2fcec249fb3275b8c2ebd766e9114e7fda334367d9de10fd"
    sha256 arm64_tahoe:       "c7b866645e66a09d319b145b5c93f7a36c4376d8ffc98513db4188a57e442409"
    sha256 arm64_sequoia:     "6685ebf888aaddb9c991da0628fa24c2a4d23e76639a21a927ad704dd0f341bf"
    sha256 arm64_linux:       "3891d64fe1abb459c171e607938b1d690ca48ba827e71418ef440d2fe571489b"
    sha256 x86_64_linux:      "646b686fba6b1963c86b5279c832f6a328018d80246b67e40aef16219a043eac"
  end

  depends_on "pkgconf" => :build
  depends_on "lz4"
  depends_on "lzo"
  depends_on "openssl@4"
  depends_on "pkcs11-helper"

  on_linux do
    depends_on "libcap-ng"
    depends_on "libnl"
    depends_on "linux-pam"
    depends_on "net-tools"
  end

  deny_network_access!

  def install
    system "./configure", "--disable-silent-rules",
                          "--with-crypto-library=openssl",
                          "--enable-pkcs11",
                          *std_configure_args
    inreplace "sample/sample-plugins/Makefile" do |s|
      if OS.mac?
        s.gsub! Superenv.shims_path/"pkg-config", formula_opt_bin("pkgconf")/"pkg-config"
      else
        s.gsub! Superenv.shims_path/"ld", "ld"
      end
    end
    system "make", "install"

    (doc/"samples").install Dir["sample/sample-*"]
    (etc/"openvpn").install doc/"samples/sample-config-files/client.conf"
    (etc/"openvpn").install doc/"samples/sample-config-files/server.conf"

    # We don't use mbedtls, so this file is unnecessary & somewhat confusing.
    rm doc/"README.mbedtls"

    (var/"run/openvpn").mkpath
  end

  service do
    run [opt_sbin/"openvpn", "--config", etc/"openvpn/openvpn.conf"]
    keep_alive true
    require_root true
    working_dir etc/"openvpn"
  end

  test do
    system sbin/"openvpn", "--show-ciphers"
  end
end
