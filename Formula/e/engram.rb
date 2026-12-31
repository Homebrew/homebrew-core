class Engram < Formula
  desc "Persistent memory system for AI coding agents"
  homepage "https://engram.gentlemanprogramming.com/"
  url "https://github.com/Gentleman-Programming/engram/archive/refs/tags/v3.10.0.tar.gz"
  sha256 "c647448d167c4fadd51b5b910c3840e21e0c507a7f34d11e947bda29e8930fa9"
  license "MIT"
  head "https://github.com/Gentleman-Programming/engram.git", branch: "main"

  bottle do
    manifest_sha256 "333461cd009866b0bf751ef82e582fb582d84d62f8c61e4b3d3824668fd71868"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a3d4b32aaef7443b3f146030e03cbbbc19c864b4a0755315132cd671b1e9df57"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a3d4b32aaef7443b3f146030e03cbbbc19c864b4a0755315132cd671b1e9df57"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a3d4b32aaef7443b3f146030e03cbbbc19c864b4a0755315132cd671b1e9df57"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ccce6e7f83304af3312ccbd5294f65f9c37e4ca088bbbfbafc82e50f9ddb50fc"
    sha256 cellar: :any,                 x86_64_linux:      "9fff20246115926bf8873b9adf8372f72a9f1d08407330dda94b43d2a859f846"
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
