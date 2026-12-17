class Engram < Formula
  desc "Persistent memory system for AI coding agents"
  homepage "https://engram.gentlemanprogramming.com/"
  url "https://github.com/Gentleman-Programming/engram/archive/refs/tags/v3.8.0.tar.gz"
  sha256 "2e319bf81fef8733310bb224be4131f0d617538b8587d191c94b5a9c99513973"
  license "MIT"
  head "https://github.com/Gentleman-Programming/engram.git", branch: "main"

  bottle do
    manifest_sha256 "ee22bfd39ffde055f03c2f6252ecdac50d79cb5384e0f13dc55c5137a15c85ce"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e4ea606b5707423d2daa6a45d2bb601b9e6302e7133db0d6a3bf7d20fc091f5e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e4ea606b5707423d2daa6a45d2bb601b9e6302e7133db0d6a3bf7d20fc091f5e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e4ea606b5707423d2daa6a45d2bb601b9e6302e7133db0d6a3bf7d20fc091f5e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "921511a2f2b3998cecb42c375a99fa5ba7e355937e0c0cda342e3c3951bbd726"
    sha256 cellar: :any,                 x86_64_linux:      "91b731685cda6e8215bd798c31ed0b8ff6bf075dbb9baa470e5487cf433cc660"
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
