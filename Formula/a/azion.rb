class Azion < Formula
  desc "CLI for the Azion service"
  homepage "https://github.com/aziontech/azion"
  url "https://github.com/aziontech/azion/archive/refs/tags/4.30.0.tar.gz"
  sha256 "999ad2f7f938be516439dc68c998ff74e8886df243207051e0f327edd62e2323"
  license "MIT"
  head "https://github.com/aziontech/azion.git", branch: "main"

  bottle do
    manifest_sha256 "8126d5b4c3d8d88d60b6347d3cc646e298615e59bd4f2b7b9856ead940a4b076"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7868cd0261295c0730a06af6e2d60410675e9be4e5d59a3e6b761747e0cb86b6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7868cd0261295c0730a06af6e2d60410675e9be4e5d59a3e6b761747e0cb86b6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7868cd0261295c0730a06af6e2d60410675e9be4e5d59a3e6b761747e0cb86b6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8dd58e619fdabde6f32ac6530e72e66edf58d63b5283c38650f01817deddc0fb"
    sha256 cellar: :any,                 x86_64_linux:      "2b07852175346180affe650550015c8dab7150e8e0b0269719b429ed02403549"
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
