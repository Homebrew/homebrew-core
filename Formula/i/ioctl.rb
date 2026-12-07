class Ioctl < Formula
  desc "Command-line interface for interacting with the IoTeX blockchain"
  homepage "https://docs.iotex.io/"
  url "https://github.com/iotexproject/iotex-core/archive/refs/tags/v2.5.3.tar.gz"
  sha256 "82b42fd82138faa9923081e7fda3f9cfba479ceabdd11c4b3800ed2e8aa7f510"
  license "Apache-2.0"
  head "https://github.com/iotexproject/iotex-core.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "0e27a1cedd77c647b93e2277bc8c99a3f6fbcfb70ebbf48e8e9ca7c7a818b296"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d266b61334a45c52a22496392921fa2a199461a88cbaaac30b3759583432ccfe"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "90ad15014b8e27e64b5a33ef69af37e923f771ee212d6573887365b7635c2325"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1f94aa6cb94f630134d5c9c4f974c5050790e71f4a3e2c436e20d67d68b967da"
    sha256 cellar: :any,                 arm64_linux:       "bc71dbaf4d5053831d81c73eaee1ba064b045a77a965b013fd970b14296db992"
    sha256 cellar: :any,                 x86_64_linux:      "22a28044df5e19f3e686fce948e6612c76bf0bc44dcfe1e9e86443517de57a3a"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "1"
    ldflags = %W[
      -X github.com/iotexproject/iotex-core/v2/pkg/version.PackageVersion=#{version}
      -X github.com/iotexproject/iotex-core/v2/pkg/version.PackageCommitID=#{tap.user}
      -X github.com/iotexproject/iotex-core/v2/pkg/version.GitStatus=clean
      -X github.com/iotexproject/iotex-core/v2/pkg/version.GoVersion=#{Formula["go"].version}
      -X github.com/iotexproject/iotex-core/v2/pkg/version.BuildTime=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:, tags: "nosilkworm"), "./tools/ioctl"

    generate_completions_from_executable(bin/"ioctl", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ioctl version")

    output = shell_output("#{bin}/ioctl config set endpoint api.iotex.one:443")
    assert_match "Endpoint is set to api.iotex.one:443", output
  end
end
