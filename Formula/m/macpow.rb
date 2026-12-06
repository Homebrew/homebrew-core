class Macpow < Formula
  desc "Real-time power consumption monitor for Apple Silicon Macs"
  homepage "https://github.com/k06a/macpow"
  url "https://github.com/k06a/macpow/archive/refs/tags/v0.2.0.tar.gz"
  sha256 "81d40a1f9afe4f56a8915e3ab85f8c199a1a4921013b0308e31e08cc94dac6e7"
  license "MIT"
  head "https://github.com/k06a/macpow.git", branch: "main"

  bottle do
    manifest_sha256 "722466f77419b24cd846a1a0a710928ff0659238d45ca7b533ae9d9e18af5df8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "99eab1d703553f66f8a4d56536ee7de24f753cb29275447945cbcb9f8fbc6192"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a9ee5176a8a9b85d15045373b301ab6787bd77eaee1d808f624ae2fb63d36217"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8cccbc434ad78a6c7fa890879ad6baae2c92810457a16b6ddc86d8a5a1faf97e"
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
