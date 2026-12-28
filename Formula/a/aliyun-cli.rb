class AliyunCli < Formula
  desc "Universal Command-Line Interface for Alibaba Cloud"
  homepage "https://github.com/aliyun/aliyun-cli"
  url "https://github.com/aliyun/aliyun-cli/archive/refs/tags/v3.7.5.tar.gz"
  sha256 "4c0b06c466f7b174bc36cc980698e34ce9645baaed2cddde8c823fe01cf04b4b"
  license "Apache-2.0"
  head "https://github.com/aliyun/aliyun-cli.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "1d47535d239204bf235021b11626df1ab8b3214c2efb8891d56688d5ef517844"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "66e10ff3505a9f9e4d6f9efb69fa05ca69747ef5a47b9bc56b27c3417357840c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "66e10ff3505a9f9e4d6f9efb69fa05ca69747ef5a47b9bc56b27c3417357840c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "66e10ff3505a9f9e4d6f9efb69fa05ca69747ef5a47b9bc56b27c3417357840c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "81a73ef82991ea070eb03ad1d75c316facf2ff7638c28ec49b2ad4e5c952e4ee"
    sha256 cellar: :any,                 x86_64_linux:      "5eaa422481bae6792d5436951e072d160d8429824d32f780da9f682dab9e18f2"
  end

  depends_on "go" => :build

  resource "aliyun-openapi-meta" do
    url "https://github.com/aliyun/aliyun-openapi-meta/archive/ce2b8b2f37eef0c30089f299c710508dbff1eef0.tar.gz"
    version "ce2b8b2f37eef0c30089f299c710508dbff1eef0"
    sha256 "e22253f68cbea7ffe5534754e90a4250c91f2f58945757516816270b46ac9469"

    livecheck do
      url "https://api.github.com/repos/aliyun/aliyun-cli/contents/aliyun-openapi-meta?ref=v#{LATEST_VERSION}"
      strategy :json do |json|
        json["sha"]
      end
    end
  end

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    (buildpath/"aliyun-openapi-meta").install resource("aliyun-openapi-meta")
    system "go", "generate", "./bundledmeta"

    ldflags = "-X github.com/aliyun/aliyun-cli/v#{version.major}/cli.Version=#{version}"
    system "go", "build", *std_go_args(output: bin/"aliyun", ldflags:), "-tags", "aliyun_cli_packed_meta", "./main"
  end

  test do
    version_out = shell_output("#{bin}/aliyun version")
    assert_match version.to_s, version_out

    help_out = shell_output("#{bin}/aliyun --help")
    assert_match "Alibaba Cloud Command Line Interface Version #{version}", help_out
    assert_match "Quick Start:", help_out
    assert_match "aliyun ecs DescribeRegions", help_out

    dry_run_out = shell_output("#{bin}/aliyun ecs DescribeRegions --cli-dry-run --region cn-hangzhou")
    assert_match "Endpoint: ecs-cn-hangzhou.aliyuncs.com", dry_run_out
    assert_match "Action:   DescribeRegions", dry_run_out

    oss_out = shell_output("#{bin}/aliyun oss")
    assert_match "Object Storage Service", oss_out
    assert_match "aliyun oss [command] [args...] [options...]", oss_out
  end
end
