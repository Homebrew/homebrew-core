class AliyunCli < Formula
  desc "Universal Command-Line Interface for Alibaba Cloud"
  homepage "https://github.com/aliyun/aliyun-cli"
  url "https://github.com/aliyun/aliyun-cli/archive/refs/tags/v3.7.0.tar.gz"
  sha256 "4786b4879c27af278794042362f8ca4c9574b6e256dbad21aec4612ff46ae9b1"
  license "Apache-2.0"
  head "https://github.com/aliyun/aliyun-cli.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "7bafa0a9949fac56c3d30ace25bbd478cd42be632463537c918c9769f1e03850"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2d1a624e72fa163ce87e066470eda3d1b4d733a1d22f31de97bc5410516fd468"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2d1a624e72fa163ce87e066470eda3d1b4d733a1d22f31de97bc5410516fd468"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2d1a624e72fa163ce87e066470eda3d1b4d733a1d22f31de97bc5410516fd468"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "52ad768a6a8dfa4331e5f6d57ed065d9f807feb58b58979323b10ad7e2e0a5a9"
    sha256 cellar: :any,                 x86_64_linux:      "fc71171e9fc1f20c5e35d00d7d28f60b1dec8006d774b515e7f455321598afa0"
  end

  depends_on "go" => :build

  resource "aliyun-openapi-meta" do
    url "https://github.com/aliyun/aliyun-openapi-meta/archive/97ca5791ab47ca34587eb2e1957186741b2b733e.tar.gz"
    version "97ca5791ab47ca34587eb2e1957186741b2b733e"
    sha256 "369d3d5eb1df62f57a14d43ad41f0aba527a81a8345a6cdd61fd1dc867e1b126"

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
