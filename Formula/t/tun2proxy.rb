class Tun2proxy < Formula
  desc "Tunnel (TUN) interface for SOCKS and HTTP proxies"
  homepage "https://github.com/tun2proxy/tun2proxy"
  url "https://static.crates.io/crates/tun2proxy/tun2proxy-0.8.10.crate"
  sha256 "5ba42e9cd9a82bcb07447839ee7b68d1915d0140ea79f41351f04ae827b5f20a"
  license "MIT"
  head "https://github.com/tun2proxy/tun2proxy.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "0c8347e2b8a4eb64b74b4e037d7ba12d845f9e110192c31fa4c7a7540da8bef1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fb9d7619715a1a56259c6c4113a76e4910a9d454231badc4557f3943fc437bb3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d0ab4c78b2bc6986475df7d8ee6872a295d60562805190f6a5254dab38281b59"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9c815053b16e2c9c1cbad2cf303b67f86e01f8a5ebacc77b61e0bd96e340ed19"
    sha256 cellar: :any,                 arm64_linux:       "8f7b418a3e3f55f4b976b149ea1471c2cbe12c45063b259ba4f52b7ceb7caadb"
    sha256 cellar: :any,                 x86_64_linux:      "110d833ef8274345ce92d3c871b3a7c6157d3a792bf0a74fb69107f9d7bb5749"
  end

  depends_on "rust" => :build

  allow_network_access! :test

  def fetch
    system "cargo", "generate-lockfile" if build.head?
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tun2proxy-bin --version")

    expected = if OS.mac?
      "Operation not permitted (os error 1)"
    else
      "No such file or directory (os error 2)"
    end

    assert_match expected, shell_output("#{bin}/tun2proxy-bin --proxy socks5://127.0.0.1:1080 --tun utun4 2>&1", 1)
  end
end
