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
    manifest_sha256 "0a34e51d3ef65b1018fae711058c29f4eb9248252ae7768bd78af83b4a9fee69"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1209006d71f01485ab799ae84443b1b897abc93a4525c81a3cb5dc00c0a60e8a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f8d6f6fd1e96a383f5dbedb2d72cde64d11ea71385336aa7150d376ac9737f7e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6a818445e568f269a11243b1e9df0b3a12aad16581a35831772988908e53e2ec"
    sha256 cellar: :any,                 arm64_linux:       "b6d086676c8af0e0e617161ddd6e05ea5855cdde2269fac61f2ef480f5b95446"
    sha256 cellar: :any,                 x86_64_linux:      "35a99f5c32d8fbc952365c4e4ea187e82f310f7a97d0d243388805f556c08a68"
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
