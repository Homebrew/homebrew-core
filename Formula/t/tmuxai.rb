class Tmuxai < Formula
  desc "AI-powered, non-intrusive terminal assistant"
  homepage "https://tmuxai.dev/"
  url "https://github.com/alvinunreal/tmuxai/archive/refs/tags/v2.7.0.tar.gz"
  sha256 "a64d54e0cfc79ceef0b97403abbc241f66651fbc1a93f76b246462b6940dce65"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "7c8d9c300e580abeec68502d4e36c03ec45107f5e4147901b3aa38e897e95ddb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d8dbf62a7515ff1bb7f1fb7116df3246a85cae9112a08fb731da3bccca7cd760"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d8dbf62a7515ff1bb7f1fb7116df3246a85cae9112a08fb731da3bccca7cd760"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d8dbf62a7515ff1bb7f1fb7116df3246a85cae9112a08fb731da3bccca7cd760"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9be18af1674e0b9fd4b4f44180905690c48074a6ab8456a01159236d9362250f"
    sha256 cellar: :any,                 x86_64_linux:      "5e5adeb7f1bbdee3b99d0454b153f5bb90a84ad8ebe43dda83df5610d56ea107"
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
