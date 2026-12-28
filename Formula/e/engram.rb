class Engram < Formula
  desc "Persistent memory system for AI coding agents"
  homepage "https://engram.gentlemanprogramming.com/"
  url "https://github.com/Gentleman-Programming/engram/archive/refs/tags/v3.9.0.tar.gz"
  sha256 "c51d5a1bfd2873d05c1f632914c9c382c0e62b583b738f1aa61060256693ee97"
  license "MIT"
  head "https://github.com/Gentleman-Programming/engram.git", branch: "main"

  bottle do
    manifest_sha256 "8b5c1e361e272b6f2eae41588a7598a5dce2862b16c5636e365a35ef35f5874a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9f25fd2ca49403ffb78260491b7d57aee102613b620c4f58c846e2e70c20a1d2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9f25fd2ca49403ffb78260491b7d57aee102613b620c4f58c846e2e70c20a1d2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9f25fd2ca49403ffb78260491b7d57aee102613b620c4f58c846e2e70c20a1d2"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4579466f4f6ee554d554faa1c2efd5afb36bc15183412ceed48e73ae23867c7f"
    sha256 cellar: :any,                 x86_64_linux:      "14b38284c795ea75570f1e6e36b02ba2ee3a1f56c544dc00fdaa5c84f1116832"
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
