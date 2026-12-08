class Macpow < Formula
  desc "Real-time power consumption monitor for Apple Silicon Macs"
  homepage "https://github.com/k06a/macpow"
  url "https://github.com/k06a/macpow/archive/refs/tags/v0.3.0.tar.gz"
  sha256 "5afdf2cb96497eb7f6adbb2f6ee69e32654a0482db0bf6dd79bd6c73331c445d"
  license "MIT"
  head "https://github.com/k06a/macpow.git", branch: "main"

  bottle do
    manifest_sha256 "9c198426af91c4f30ffacddde5d8d7dc782b0494856fe2216656386bce442159"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a382b2bca51fb2cc6045139fe48148997db1b8103ef1704c5e1129cf9290e4ff"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d2b4439d38bd0207be1ea35a2a91c6a8059d17ed5b2843a7f402fe8511d3a85a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fa0df6b9653a86e1905dd4f02b9a97f5dda69d764c643bb387c3c582269ce89a"
  end

  depends_on "rust" => :build
  depends_on arch: :arm64
  depends_on :macos

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    require "expect"
    require "pty"

    assert_match version.to_s, shell_output("#{bin}/macpow --version")

    json = JSON.parse(shell_output("#{bin}/macpow --json | head -n 1"))
    dram_gb = Utils.safe_popen_read("sysctl", "-n", "hw.memsize").to_i / (1024 ** 3)
    assert_equal dram_gb, json["dram_gb"]

    PTY.spawn(bin/"macpow") do |r, w, pid|
      r.winsize = [40, 120]
      # Power tree title shows the cursor position and row count, e.g. `(3/17)`
      refute_nil r.expect(%r{\(\d+/\d+\)}, 30)
      w.write "q"
      r.read
      Process.wait(pid)
    end
    assert_predicate $CHILD_STATUS, :success?
  end
end
