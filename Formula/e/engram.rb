class Engram < Formula
  desc "Persistent memory system for AI coding agents"
  homepage "https://engram.gentlemanprogramming.com/"
  url "https://github.com/Gentleman-Programming/engram/archive/refs/tags/v3.10.0.tar.gz"
  sha256 "c647448d167c4fadd51b5b910c3840e21e0c507a7f34d11e947bda29e8930fa9"
  license "MIT"
  head "https://github.com/Gentleman-Programming/engram.git", branch: "main"

  bottle do
    manifest_sha256 "d6ccf0b15b0210b9ff785d0f97311467859da38a1642aa2d4452d36d9bfc683d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "eae45e6903806f93915c0cf98c8cac4833824614438aca841d50d42b7d2503fb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "eae45e6903806f93915c0cf98c8cac4833824614438aca841d50d42b7d2503fb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "eae45e6903806f93915c0cf98c8cac4833824614438aca841d50d42b7d2503fb"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e83f42597039b1287910e59ef1a50ab993981a4e9359de2a0ef487838d783af0"
    sha256 cellar: :any,                 x86_64_linux:      "ef24404b953650b35509f3ad6392b681ae46e3fc9517e2de00a9848ea868b710"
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
