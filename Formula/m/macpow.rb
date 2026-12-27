class Macpow < Formula
  desc "Real-time power consumption monitor for Apple Silicon Macs"
  homepage "https://github.com/k06a/macpow"
  url "https://github.com/k06a/macpow/archive/refs/tags/v0.3.1.tar.gz"
  sha256 "0b11e7a64b12a616ef99ba88ff1a045a473b0430a42ce865560c4d3a9ace6efb"
  license "MIT"
  head "https://github.com/k06a/macpow.git", branch: "main"

  bottle do
    manifest_sha256 "ba0c4c46e7484816e8ae1a232a462a010f85b9ebb50828f3374ecfc799208d9f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "89880e54bf92b8a3b389390591007ffb0fce288d403d3e77f60e2af5a56d25ad"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "48bbb5ec839b056869ca89b62b8c704594f28a3aaf3687bff43c5ec40f446b7a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "39dffc40d305a5a71191ade34227acaf72f9131d2087a59e7f3de32adbffba60"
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
