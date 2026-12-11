class AliyunCli < Formula
  desc "Universal Command-Line Interface for Alibaba Cloud"
  homepage "https://github.com/aliyun/aliyun-cli"
  url "https://github.com/aliyun/aliyun-cli/archive/refs/tags/v3.6.3.tar.gz"
  sha256 "e868c3d6f2f9456c905e39c0d376f751aff395cb8a455984d8e700b358c750e6"
  license "Apache-2.0"
  head "https://github.com/aliyun/aliyun-cli.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "b4c764816aa79bf5c916f3f0020591ba50a6370856263eedb9d48b60820c38e3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "99e8ab16fbd963c002fdd6d96600b07b16d47ceb86a7ef3a448b2c465a5f9ee6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "99e8ab16fbd963c002fdd6d96600b07b16d47ceb86a7ef3a448b2c465a5f9ee6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "99e8ab16fbd963c002fdd6d96600b07b16d47ceb86a7ef3a448b2c465a5f9ee6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "cdf9d858e1c0be6a01e28a51f8dea9b46619623ca5ff641f43e1e9f31c344683"
    sha256 cellar: :any,                 x86_64_linux:      "081630d8c5d264850a44bb60350219efd34fb881b621ac72f0c10961bd5bc6ac"
  end

  depends_on "go" => :build

  resource "aliyun-openapi-meta" do
    url "https://github.com/aliyun/aliyun-openapi-meta/archive/2b9b833afb8b1b6d7a5e77ecf437b6bc8d7abf1d.tar.gz"
    version "2b9b833afb8b1b6d7a5e77ecf437b6bc8d7abf1d"
    sha256 "cdf0ee6f911015ee89061f5efae6fa70fd0c1689d019016cf2ae14d7ed5b7e45"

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
