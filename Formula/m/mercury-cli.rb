class MercuryCli < Formula
  desc "CLI interface for Mercury banking"
  homepage "https://github.com/MercuryTechnologies/mercury-cli"
  url "https://github.com/MercuryTechnologies/mercury-cli/archive/refs/tags/v0.14.0.tar.gz"
  sha256 "6949fdf47eb3b8210c721220dd0be0fcb0d1813f130ff089b73c0e9d3917f926"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "c8aa686587a34b36a42a0624f699d1f91cba0be3b60a184e6632c5c2adf83eea"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c53ad8581f62dc47c9f872279e8f076ea91c9dec4e492baab82f2b2489e04648"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c53ad8581f62dc47c9f872279e8f076ea91c9dec4e492baab82f2b2489e04648"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c53ad8581f62dc47c9f872279e8f076ea91c9dec4e492baab82f2b2489e04648"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ab61eaab2d6182ed2b133d23fd8ad7b0b3f0536a4e740a39bb4ca96fe6212329"
    sha256 cellar: :any,                 x86_64_linux:      "d37c00c4fe32a269ef1f845704533c2f5fec281589e6efa601c205de8851c063"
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
