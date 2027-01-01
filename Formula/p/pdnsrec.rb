class Pdnsrec < Formula
  desc "Non-authoritative/recursing DNS server"
  homepage "https://www.powerdns.com/powerdns-recursor"
  url "https://downloads.powerdns.com/releases/pdns-recursor-5.4.9.tar.xz"
  sha256 "66feabd86e32d5fb38e50664e79942f64badeb7232d7dec5bc3da268b4e381ff"
  license "GPL-2.0-only" # with OpenSSL Exception (non-SPDX)
  revision 1

  livecheck do
    url "https://downloads.powerdns.com/releases/"
    regex(/href=.*?pdns-recursor[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "5c40a4c3c8bcd969d741b479494399d5bb8a6289eef3fad6751c64662d9ccc27"
    sha256 arm64_golden_gate: "19447e5248516fa9125df420842fbcf42cfa1ba2cea20643a598793503518b5f"
    sha256 arm64_tahoe:       "5ff3e883671f26a8a7bef822733c222502bd2b0a5dd3601920d2b863dd7d10b3"
    sha256 arm64_sequoia:     "24b8dca73262bf508d97492c308e37e3ae3c8d4b33d7105e57762a94b5c5bc55"
    sha256 arm64_linux:       "41a8e5c0b44229d7a58eb9c9836e68120c84c5e4c7ca3158ba44ffd93c7e4bde"
    sha256 x86_64_linux:      "8e2fc02262d0a3d7c3145fcc6162e454dfc250e234f090993f4908e1781dd524"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "boost"
  depends_on "lua"
  depends_on "openssl@4"

  uses_from_macos "python" => :build
  uses_from_macos "curl"

  deny_network_access!

  def fetch
    cd "rec-rust-lib/rust" do
      system "cargo", "fetch", *std_cargo_fetch_args
    end
  end

  def install
    openssl_prefix = dep("openssl").opt_prefix
    args = %W[
      --sysconfdir=#{etc}/powerdns
      --disable-silent-rules
      --with-boost=#{formula_opt_prefix("boost")}
      --with-libcrypto=#{openssl_prefix}
      --with-lua
      --without-net-snmp
    ]

    system "./configure", *args, *std_configure_args
    system "make", "install"
  end

  test do
    output = shell_output("#{sbin}/pdns_recursor --version 2>&1")
    assert_match "PowerDNS Recursor #{version}", output
  end
end
