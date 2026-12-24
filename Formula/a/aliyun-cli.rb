class AliyunCli < Formula
  desc "Universal Command-Line Interface for Alibaba Cloud"
  homepage "https://github.com/aliyun/aliyun-cli"
  url "https://github.com/aliyun/aliyun-cli/archive/refs/tags/v3.7.4.tar.gz"
  sha256 "06eb8ff9a5b94c576eca29c268cab1f79eec0622b6cd8ccf8653192a644144dc"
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
    url "https://github.com/aliyun/aliyun-openapi-meta/archive/cf2b21f163f5f8feb594c65167bc70997b0e438e.tar.gz"
    version "cf2b21f163f5f8feb594c65167bc70997b0e438e"
    sha256 "b837ebe5bd482cc53969d97b4c7ca001e703d7a44f79386ac604c86565a932dd"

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
