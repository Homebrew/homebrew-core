class Azion < Formula
  desc "CLI for the Azion service"
  homepage "https://github.com/aziontech/azion"
  url "https://github.com/aziontech/azion/archive/refs/tags/4.29.0.tar.gz"
  sha256 "a61e123fb3a9d700de134dd7fdab5792d70006f4d3f4814b51f299face6a9463"
  license "MIT"
  head "https://github.com/aziontech/azion.git", branch: "main"

  bottle do
    rebuild 1
    manifest_sha256 "daf1e710caf71205c4de7acf4c588dd80b5beb0e46641c119d9435b5c6195dfa"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2afc20e9dfb6becfadb47b9c649d5437b781c7dfe329fc7354c5c96054820be8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2afc20e9dfb6becfadb47b9c649d5437b781c7dfe329fc7354c5c96054820be8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2afc20e9dfb6becfadb47b9c649d5437b781c7dfe329fc7354c5c96054820be8"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "79241927dfa3ab7a206dce4cab9b2b009418cdab05ac0b57f5e994a2ebeb9c57"
    sha256 cellar: :any,                 x86_64_linux:      "8aac7d78ca75e758b067eb8d750d3401248ec5820126ea657e61078dbe5b1963"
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
