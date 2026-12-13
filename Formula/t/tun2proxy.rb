class Tun2proxy < Formula
  desc "Tunnel (TUN) interface for SOCKS and HTTP proxies"
  homepage "https://github.com/tun2proxy/tun2proxy"
  url "https://static.crates.io/crates/tun2proxy/tun2proxy-0.8.8.crate"
  sha256 "545a7a3a54d7e96bdb8733ca7b44dbeefe1446b3d7e47bd90c6e6cd104bc38ca"
  license "MIT"
  head "https://github.com/tun2proxy/tun2proxy.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "5a9a0c143787fa52bb1375e0a7a1fc7ba60f9f9e68c2cbbb96141fa5e537e25c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c2aff082bdcf2a36d6d8fad54780110acd6e2df8b3f8bd13f65099a08599ef0a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d1b716993e16cf4a49162e889942a96e5e8699a0dec383af6d1dafb2c4670151"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "71e2ca17288cbfd7314f3667756d6422a0815003e15449eff017e73bda554fe7"
    sha256 cellar: :any,                 arm64_linux:       "1de60f4704fe34d859393898aaa84b1f430e840174c8fbb200425a7035b358a4"
    sha256 cellar: :any,                 x86_64_linux:      "3d2f0f939aed5b7f8456e84d8b011d319f5efcd24679d82175923a31731f12b4"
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
