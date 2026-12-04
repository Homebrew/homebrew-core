class Vestige < Formula
  desc "Local Rust safety kernel, 102 PreToolUse guardrails, and causal agent memory"
  homepage "https://samvallad33.github.io/vestige/"
  url "https://github.com/samvallad33/vestige/archive/refs/tags/v7.1.1.tar.gz"
  sha256 "557ea60438eeb5fe0b8f22568444073c7a9947931fd27020d46c23dc04820c73"
  license "AGPL-3.0-only"
  head "https://github.com/samvallad33/vestige.git", branch: "main"

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/vestige-mcp")
    system "cargo", "install", *std_cargo_args(path: "crates/vestige-hook")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/vestige --version")
    assert_match version.to_s, shell_output("#{bin}/vestige-hook --version")

    payload = '{"tool_name":"Bash","tool_input":{"command":"rm -rf /"}}'
    output = pipe_output("#{bin}/vestige-hook gate --no-receipt 2>&1", payload, 2)
    assert_match "OP-001", output
  end
end
