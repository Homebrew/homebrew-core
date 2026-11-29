class Macpow < Formula
  desc "Real-time power consumption monitor for Apple Silicon Macs"
  homepage "https://github.com/k06a/macpow"
  url "https://github.com/k06a/macpow/archive/refs/tags/v0.1.22.tar.gz"
  sha256 "ebbb10c734b947db20a026b61dff8e3fd8273f31fc8fc96010e5cc39efee519d"
  license "MIT"
  head "https://github.com/k06a/macpow.git", branch: "main"

  bottle do
    manifest_sha256 "85f06f9c72092bb1d940ec5b9bf92e243c14333d4202957bd2c126bdaa1df7ec"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0538b091fc5c1e210eca389d4501042b0206ce9dc498f390e06c0afbed70c7dd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "965590c7e5a83b21658be46c53e7bf7de3148da425c4edf370aba248c2070326"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "122c2cb7524fc41cc0518f608074124481f5839ccfc47f7a78a19bc60d91ed21"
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
