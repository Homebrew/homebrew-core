class AgentDesktop < Formula
  desc "Native desktop automation CLI for AI agents"
  homepage "https://agent-browser.dev/desktop"
  url "https://github.com/vercel-labs/agent-desktop/archive/refs/tags/v1.4.0.tar.gz"
  sha256 "72a7a29d44cb4f7786a1716acc4d6f81e9b2e038bb1ebeb9b797659c8508f8a9"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "c6cb836022f2a7b1d746d89fea52f8929b3ddc072b083acc29fb145ee0cda0a6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a998a06a19bffd77560b2449782f7a0e128fe3fa46b22842e0d6a87b64cb66a9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3077a4feb455783ec8978adc7a70ede8f45748d4812a9daa1ec0a9a185c428d0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "090f5afe34ded06a34573f97e080d69e8a7b1fe01a12e6c5e124ee5d472f04bf"
    sha256 cellar: :any,                 arm64_linux:       "c80f446188df1c4e47f71aba8dc0617b86527e6b961ef3dbda5dd8b90635133c"
    sha256 cellar: :any,                 x86_64_linux:      "e61337c0fc4fea6e33ee12c250cb08bceb2b097c46f1ba024e3d52967dc87d86"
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
