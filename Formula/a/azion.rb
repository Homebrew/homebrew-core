class Azion < Formula
  desc "CLI for the Azion service"
  homepage "https://github.com/aziontech/azion"
  url "https://github.com/aziontech/azion/archive/refs/tags/4.28.0.tar.gz"
  sha256 "b9b8a8b85e09a6ae91642fc3f243c1b7556e695bedc47ca09393edab87fbf503"
  license "MIT"
  head "https://github.com/aziontech/azion.git", branch: "main"

  bottle do
    manifest_sha256 "46a90b0296044164ad136ea93a2e186c301b90a720cf2e0ceb03d807f70f05e2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "91959586b4bf66f5c4f170d8ec12973854e85506ce781ac8d7989f1e75cfc558"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "91959586b4bf66f5c4f170d8ec12973854e85506ce781ac8d7989f1e75cfc558"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "91959586b4bf66f5c4f170d8ec12973854e85506ce781ac8d7989f1e75cfc558"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6a2fe557fd79ee2c2b0ebb78eaa51d14ec2ce0df7e2543ba92a1fc0b0b74e612"
    sha256 cellar: :any,                 x86_64_linux:      "de67f5e97c99fb6a853af7bdca1271762c3bf64ebebe37e4ab2d9db83bb045a9"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/aziontech/azion-cli/pkg/cmd/version.BinVersion=#{version}
      -X github.com/aziontech/azion-cli/pkg/constants.ApiURL=https://api.azionapi.net
      -X github.com/aziontech/azion-cli/pkg/constants.ApiV4URL=https://api.azion.com/v4
      -X github.com/aziontech/azion-cli/pkg/constants.ApiV6URL=https://api.azion.com/v6
      -X github.com/aziontech/azion-cli/pkg/constants.AuthURL=https://sso.azion.com/api
      -X github.com/aziontech/azion-cli/pkg/constants.StorageApiURL=https://api.azion.com/v4
      -X github.com/aziontech/azion-cli/pkg/constants.StorageApiV6URL=https://api.azion.com/v6
      -X github.com/aziontech/azion-cli/pkg/constants.S3Endpoint=https://s3.us-east-005.azionstorage.net
      -X github.com/aziontech/azion-cli/pkg/constants.S3Region=us-east
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/azion"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/azion --version")
    assert_match "Failed to build your resource", shell_output("#{bin}/azion build --yes 2>&1", 1)
  end
end
