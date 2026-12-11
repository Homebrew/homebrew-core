class MercuryCli < Formula
  desc "CLI interface for Mercury banking"
  homepage "https://github.com/MercuryTechnologies/mercury-cli"
  url "https://github.com/MercuryTechnologies/mercury-cli/archive/refs/tags/v0.15.1.tar.gz"
  sha256 "274880399342ae5e2df3c50e689525898cd251631e085f6ff0180b03e97fc265"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "44c7d71f06b2fef55e422deaa9f94a26feead04bafd3ff95eb9ee37ef3bc579e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2c057e6d04c04ef0a1e491a90410d3996c30e98d493deb7ef23632e5cd353c46"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2c057e6d04c04ef0a1e491a90410d3996c30e98d493deb7ef23632e5cd353c46"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2c057e6d04c04ef0a1e491a90410d3996c30e98d493deb7ef23632e5cd353c46"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f56bac2a5684ddab4fe7c9c1ae1f710a65c92cde438cf8ffea586b444a820ef1"
    sha256 cellar: :any,                 x86_64_linux:      "5d12b46330816ebd6cf5f8b3dc6f7b327963cf5f9a94ad4b771fc32056f8ddaa"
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
