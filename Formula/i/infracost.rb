class Infracost < Formula
  desc "Cost estimates for Terraform, Terragrunt, and CloudFormation"
  homepage "https://www.infracost.io/docs/"
  url "https://github.com/infracost/cli/archive/refs/tags/v2.25.0.tar.gz"
  sha256 "baf3afa108b95187ffa0bc38d4758f540fd05e9d48a9809d60f5179d90c1b8d5"
  license "Apache-2.0"
  head "https://github.com/infracost/cli.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "dfd313684445237612927de1d630e5c09269cc1971bf876a4636da16f52af511"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "35e8a6e36943ead37568484c00b74e6615f80446a5d018f14be03cddc4762b06"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "35e8a6e36943ead37568484c00b74e6615f80446a5d018f14be03cddc4762b06"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "35e8a6e36943ead37568484c00b74e6615f80446a5d018f14be03cddc4762b06"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "cd811f6a204e8841c62ede786b464ccb88e53f77f534be3e0d08a8ba0061eb72"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "630540d2198cbcfbe036f952198a739224606ffd896d6655b2e1984131c63569"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "0"
    ldflags = "-X github.com/infracost/cli/version.Version=v#{version}"
    system "go", "build", *std_go_args(output: bin/"infracost", ldflags:), "main.go"

    generate_completions_from_executable(bin/"infracost", "completion")
  end

  test do
    assert_match "v#{version}", shell_output("#{bin}/infracost --version 2>&1")

    ENV["INFRACOST_CLI_AUTHENTICATION_TOKEN"] = "dummy"
    output = shell_output("#{bin}/infracost setup --no-color 2>&1", 1)
    assert_match "setup requires interactive login", output
  end
end
