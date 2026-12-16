class MercuryCli < Formula
  desc "CLI interface for Mercury banking"
  homepage "https://github.com/MercuryTechnologies/mercury-cli"
  url "https://github.com/MercuryTechnologies/mercury-cli/archive/refs/tags/v0.17.0.tar.gz"
  sha256 "f8e5c9df4eff99b92549871d90e23df74a7d6824785c65f51d78ef4ab2de2136"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "89291b369eb64b47141a6f7ce432d107a12d946a577ac8de4c3b19cb6f7a366e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ed788f7a72e588f27c1c1e968dc46924b8b9710c6c8ee380069f100d301f858f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ed788f7a72e588f27c1c1e968dc46924b8b9710c6c8ee380069f100d301f858f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ed788f7a72e588f27c1c1e968dc46924b8b9710c6c8ee380069f100d301f858f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4a8b646711ef8d901c9fb412a7d922e0d5f122fa213c8dbb673b98e32bbfcade"
    sha256 cellar: :any,                 x86_64_linux:      "14064afab9e502ef8e2c215134cbdd01a2a128314f5f1331895b19b325f0a8bc"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(output: bin/"mercury"), "./cmd/mercury"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mercury --version")
    assert_match "Authentication Status", shell_output("#{bin}/mercury status 2>&1")
    assert_match "Your dedication to modern banking has not gone unnoticed", pipe_output("#{bin}/mercury hat 2>&1")
  end
end
