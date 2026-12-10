class AgentDesktop < Formula
  desc "Native desktop automation CLI for AI agents"
  homepage "https://agent-browser.dev/desktop"
  url "https://github.com/vercel-labs/agent-desktop/archive/refs/tags/v1.4.1.tar.gz"
  sha256 "73fedb55b9b92bab73fd3d07b13971a5f87432a6decdae5d39dae780793f18a4"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "1e36cc160c1847e6aa63727b0f4cb5c33c74a6eacc96de417d6f7104e2e47dae"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2008c83220ca0381155003b3a2564d8ca298658d86984c61d2cbff966d3c4ac1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4acbc4ce6585d04a63b14460a61b60a58e35adc783770308592d60b86cdac747"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "92d30939855e99f0c85f2660ffc2e9a21af8f2f3daf9d58fa43c01aeeb6edb5b"
    sha256 cellar: :any,                 arm64_linux:       "25db4f70b9bed7f7bd91fce2dee0da1e92e91b4cb488dc98183a2d52fad23b39"
    sha256 cellar: :any,                 x86_64_linux:      "643bd353c9686588358868f3a688ea0cee1d91b2b591ea2bd2b31e68560ccde3"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "src")
    path = OS.mac? ? "crates/macos" : "crates/linux"
    system "cargo", "install", *std_cargo_args(path:)
  end

  test do
    output = JSON.parse(shell_output("#{bin}/agent-desktop version"))
    assert_equal version.to_s, output.dig("data", "version")

    output = JSON.parse(shell_output("#{bin}/agent-desktop skills get desktop"))["data"]
    assert_equal "agent-desktop", output["skill"]
    assert_match "snapshot", output["content"]
  end
end
