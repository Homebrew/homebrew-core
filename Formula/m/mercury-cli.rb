class MercuryCli < Formula
  desc "CLI interface for Mercury banking"
  homepage "https://github.com/MercuryTechnologies/mercury-cli"
  url "https://github.com/MercuryTechnologies/mercury-cli/archive/refs/tags/v0.15.2.tar.gz"
  sha256 "5d078906e18c9eb57252396636a8689d7ecd16bd10bf541d8aa4972ad695f10e"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "2c9e77a46510ee8c8e3b90087a1cdc9d9bd2911a09d607c182d6da41436f8d10"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f4595098fd8999de22dfa4ac0031398e0a22205048d073cda39d7375450e6bed"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f4595098fd8999de22dfa4ac0031398e0a22205048d073cda39d7375450e6bed"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f4595098fd8999de22dfa4ac0031398e0a22205048d073cda39d7375450e6bed"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "63a5e3c4b66837586a1a75f4f117286261fb9d382131855e50449b69f981946f"
    sha256 cellar: :any,                 x86_64_linux:      "131f679a01b0b1903a3b9325da0fa6e7eca51ae376e5cae9bbf42b74373e4fe8"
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
