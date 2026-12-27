class Logdy < Formula
  desc "Web based real-time log viewer"
  homepage "https://logdy.dev"
  url "https://github.com/logdyhq/logdy-core/archive/refs/tags/v0.23.1.tar.gz"
  sha256 "35553213175ca7088090d88ebeca7d487a570629dec6c5dfd542f5a7f5358647"
  license "Apache-2.0"
  head "https://github.com/logdyhq/logdy-core.git", branch: "main"

  bottle do
    manifest_sha256 "cdcf7f19efb282ff090c9d1bf302192bf97c5057be586f669c2b4c6e3655fe82"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6337b41d02890eeda2c593e0e052c1be3413b4da3841122d5f8e04e92bbcba02"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6337b41d02890eeda2c593e0e052c1be3413b4da3841122d5f8e04e92bbcba02"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6337b41d02890eeda2c593e0e052c1be3413b4da3841122d5f8e04e92bbcba02"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3cb360974a169112c978098d325b9c8fbc318e78c23e971860c410b96364c669"
    sha256 cellar: :any,                 x86_64_linux:      "9bae6a9e95ef034f4a755669c6b0be98f9dc58596d5f2d9b33adfaba92b97923"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.Version=#{version}")

    generate_completions_from_executable(bin/"logdy", shell_parameter_format: :cobra)
  end

  test do
    port = free_port
    r, _, pid = PTY.spawn("#{bin}/logdy stdin --port=#{port}")
    assert_match "Listen to stdin (from pipe)", r.readline
  ensure
    Process.kill("TERM", pid)
  end
end
