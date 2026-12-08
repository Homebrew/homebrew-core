class MercuryCli < Formula
  desc "CLI interface for Mercury banking"
  homepage "https://github.com/MercuryTechnologies/mercury-cli"
  url "https://github.com/MercuryTechnologies/mercury-cli/archive/refs/tags/v0.14.0.tar.gz"
  sha256 "6949fdf47eb3b8210c721220dd0be0fcb0d1813f130ff089b73c0e9d3917f926"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "eae4a53ca57c3155fbd2166271ab26019db16707e0ca490269f381ee4bb97acd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5056fcdfc80844c52bfe8f6283d97a40603fe859abc163c2206d9e382dba36ea"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5056fcdfc80844c52bfe8f6283d97a40603fe859abc163c2206d9e382dba36ea"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5056fcdfc80844c52bfe8f6283d97a40603fe859abc163c2206d9e382dba36ea"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e4fb0d5a2def970f800cf1281d1782384c0a0dda426702e01fe7e601b16fc395"
    sha256 cellar: :any,                 x86_64_linux:      "ff28010bc8743b3b10526b07b72f4f1b14c751f6f46ec0658abf5dc12c5fdace"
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
