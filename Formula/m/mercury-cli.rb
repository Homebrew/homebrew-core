class MercuryCli < Formula
  desc "CLI interface for Mercury banking"
  homepage "https://github.com/MercuryTechnologies/mercury-cli"
  url "https://github.com/MercuryTechnologies/mercury-cli/archive/refs/tags/v0.18.0.tar.gz"
  sha256 "785497f62727e552921eba4fe7346f87b244b990312888aa0b03c2308cde1b06"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "7c379e38f66fc0d176b808fd7e529272725a68b9652f2bc707ab8f5e6cdc7162"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a54d1296eba3c4548de2f8f01dd9092670a4019debf706405048d4a5f557586f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a54d1296eba3c4548de2f8f01dd9092670a4019debf706405048d4a5f557586f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a54d1296eba3c4548de2f8f01dd9092670a4019debf706405048d4a5f557586f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7d45b3e3636b39f337dbff3ecf9289198825faeaf45e82ae5273cb42ced51e21"
    sha256 cellar: :any,                 x86_64_linux:      "7ffcc5e3e3d22779763f699579db8e3b96c13cd656590b013e50c283f3018094"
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
