class Engram < Formula
  desc "Persistent memory system for AI coding agents"
  homepage "https://engram.gentlemanprogramming.com/"
  url "https://github.com/Gentleman-Programming/engram/archive/refs/tags/v3.11.0.tar.gz"
  sha256 "4253b7a86f0c137475d5445bba2d35865f62450d844f0503969564336595e440"
  license "MIT"
  head "https://github.com/Gentleman-Programming/engram.git", branch: "main"

  bottle do
    manifest_sha256 "6b29fb5ff2d0bf6c28a5fdcea88696e26fe7f8793223d13c7f077b40cde3da8e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c6c5356d151931b4576c306896781923f05802f486c17b4308863917c0c3407b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c6c5356d151931b4576c306896781923f05802f486c17b4308863917c0c3407b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c6c5356d151931b4576c306896781923f05802f486c17b4308863917c0c3407b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6d7dc9819f1e37c56217c410f5c8530ce9c338dff098e3d6e7c095d1b90207eb"
    sha256 cellar: :any,                 x86_64_linux:      "9a8aea8d7d225fe15e7dc6fc6b22a325601a47e7278316551ee081028a8517e1"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    # Homebrew manages upgrades, so disable the update check
    inreplace "internal/version/check.go", "if updateCheckDisabled() {", "if true {"

    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}"), "./cmd/engram"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/engram version")

    ENV["ENGRAM_DATA_DIR"] = testpath/"data"
    assert_match "Memory saved", shell_output("#{bin}/engram save 'Brew test' 'Homebrew formula test' 2>&1")
    output = shell_output("#{bin}/engram search Homebrew 2>&1")
    assert_match "Found 1 memories", output
    refute_match "Could not check for updates", output
  end
end
