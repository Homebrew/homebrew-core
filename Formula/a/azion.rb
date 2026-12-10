class Azion < Formula
  desc "CLI for the Azion service"
  homepage "https://github.com/aziontech/azion"
  url "https://github.com/aziontech/azion/archive/refs/tags/4.29.0.tar.gz"
  sha256 "a61e123fb3a9d700de134dd7fdab5792d70006f4d3f4814b51f299face6a9463"
  license "MIT"
  head "https://github.com/aziontech/azion.git", branch: "main"

  bottle do
    manifest_sha256 "5901e2a39952bd5688b4a72abac18ecc3e27f10f22259773edf4b18769a157ae"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "997d202c489e3e381bf1f6243415a022a3f3108abfde410d825d00cf1ad98599"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "997d202c489e3e381bf1f6243415a022a3f3108abfde410d825d00cf1ad98599"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "997d202c489e3e381bf1f6243415a022a3f3108abfde410d825d00cf1ad98599"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "56216b06aa26cef7f35e07e3dfe6a692939fef493c78e5da5e8f852438c3255c"
    sha256 cellar: :any,                 x86_64_linux:      "f42aab3243b4fc148f4f90083c1b50485dab8a950c5fcd464bdbbd7e8525dd2b"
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
