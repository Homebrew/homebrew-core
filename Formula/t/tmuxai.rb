class Tmuxai < Formula
  desc "AI-powered, non-intrusive terminal assistant"
  homepage "https://tmuxai.dev/"
  url "https://github.com/alvinunreal/tmuxai/archive/refs/tags/v2.7.1.tar.gz"
  sha256 "46a3a47b13adfae8eb66832e4b278e533408536e779040a4b565c67beae8583b"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "d5be7713323ba35a20626e144093a0096a140b971b2137008e5bd16f44a7f287"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7193bbf1c67880c30960ed9278c2ce869684712c7fa732086a5d5b66bb553802"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7193bbf1c67880c30960ed9278c2ce869684712c7fa732086a5d5b66bb553802"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7193bbf1c67880c30960ed9278c2ce869684712c7fa732086a5d5b66bb553802"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1f2a6f6fee6b29ba9cc47d17fd9237509009de8b32bb11253c726a564592957b"
    sha256 cellar: :any,                 x86_64_linux:      "96133f8fd273ec8537c194ad64b3c7c2ac631cdf5f3297c8b9f6e4cec1465663"
  end

  depends_on "go" => :build
  depends_on "tmux"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/alvinunreal/tmuxai/internal.Version=v#{version}"

    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tmuxai -v")

    output = shell_output("#{bin}/tmuxai -f nonexistent 2>&1", 1)
    assert_match "Error reading task file", output
  end
end
