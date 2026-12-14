class Splitrail < Formula
  desc "Real-time token usage tracker and cost monitor for CLI coding agents"
  homepage "https://splitrail.dev/"
  url "https://github.com/Piebald-AI/splitrail/archive/refs/tags/v3.13.2.tar.gz"
  sha256 "04cda840a10cbfdebcb1ddb8f3295afda7f7ae743cc0d2f36f8fd03deb08014a"
  license "MIT"
  head "https://github.com/Piebald-AI/splitrail.git", branch: "main"

  bottle do
    manifest_sha256 "e269612ca071077ec255a3c1a58fb0ee83ae03db18a56f25411ac8ea44b708d6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a3cabdd64eb2d7fc9f92058a9da0fba22ab17b18a75078c9f8e66cfaa63716cd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "79ad9d5c7995bfbac4a65ecf2382059a8b2e6f3be4bf04dfa633f38ab58e5cbc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "21b9a48937e684e15a3ff1e149e06e5f4cec80296ee3d9f8de90b60795648cc8"
    sha256 cellar: :any,                 arm64_linux:       "bd58c6d3d76a7d576b68b1b0a2e400ae2a23114fbd5cb4415b6df4461789cad4"
    sha256 cellar: :any,                 x86_64_linux:      "0b25b62ef0dab2e3d3b0d095f8a936b79b5686ea2d4bd4a724f754458a3be379"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/splitrail --version")

    output = shell_output("#{bin}/splitrail config init")
    assert_match "Created default configuration file", output
    assert_match "[server]", (testpath/".splitrail.toml").read
  end
end
