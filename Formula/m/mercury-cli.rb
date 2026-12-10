class MercuryCli < Formula
  desc "CLI interface for Mercury banking"
  homepage "https://github.com/MercuryTechnologies/mercury-cli"
  url "https://github.com/MercuryTechnologies/mercury-cli/archive/refs/tags/v0.15.0.tar.gz"
  sha256 "13f8e913e93a0c20f650aca12bbe1706c782fe0ebd2903d6a528b94fdffbe493"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "3715199c8f3b937658fb39e67b357e012767c790e763fdd47d2e7be15e32b7c4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4628db8315f7d29600e343234f7aa5e53f5699c246eaeab4209f6b0c6821dd61"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4628db8315f7d29600e343234f7aa5e53f5699c246eaeab4209f6b0c6821dd61"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4628db8315f7d29600e343234f7aa5e53f5699c246eaeab4209f6b0c6821dd61"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "db715a529b73f192c7033f18f1493dc2d48629ac8e0aa0ea51b823e1284a2a4d"
    sha256 cellar: :any,                 x86_64_linux:      "70988648c0e955ffd5291958d398d7f04aefab4586f5e9ccb74fa704f1289f50"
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
