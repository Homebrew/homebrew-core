class AliyunCli < Formula
  desc "Universal Command-Line Interface for Alibaba Cloud"
  homepage "https://github.com/aliyun/aliyun-cli"
  url "https://github.com/aliyun/aliyun-cli/archive/refs/tags/v3.6.0.tar.gz"
  sha256 "242a15684315eea2bedc8ea8dc326811c12298adfcfd5d7a815330f71b4eb1f7"
  license "Apache-2.0"
  head "https://github.com/aliyun/aliyun-cli.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "b7c576e1050411fdffaa9cddbf41aa742ad56d2132705341c9d3d7421aa4e6cb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2f422ee142da2177912637e532837d8170e4a74589d884a31a38bf3c9d8f01a6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2f422ee142da2177912637e532837d8170e4a74589d884a31a38bf3c9d8f01a6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2f422ee142da2177912637e532837d8170e4a74589d884a31a38bf3c9d8f01a6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "50dbe06861eac14af46a31786e3a3003b35a26f6816e20badfa94cb107067687"
    sha256 cellar: :any,                 x86_64_linux:      "f6ae5519b6a0599528d7c6812e0e93816cc8aabd449c5519fd3402ee89314bd9"
  end

  depends_on "go" => :build

  resource "aliyun-openapi-meta" do
    url "https://github.com/aliyun/aliyun-openapi-meta/archive/fa71c1e4e0c296ab3a4f366be731ca5b46f255f0.tar.gz"
    version "fa71c1e4e0c296ab3a4f366be731ca5b46f255f0"
    sha256 "ad1d3e18b41fed3ab90cb8ca142d62261f0478be1fd234c721f00e5dbd76ec79"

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
