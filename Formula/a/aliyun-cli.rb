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
    manifest_sha256 "719bea9afdbd2b1af4d4e34853b6ca88e7939e6a7b632f92f19af1f3cd32eeb9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f2450e7956ccef26634f68fa857402ef3f745c1b7e1f769230219a7966867715"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f2450e7956ccef26634f68fa857402ef3f745c1b7e1f769230219a7966867715"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f2450e7956ccef26634f68fa857402ef3f745c1b7e1f769230219a7966867715"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ca19ecee3303b11386f3a836c429aad094e81232aa13dedde5b1eca4d5aea740"
    sha256 cellar: :any,                 x86_64_linux:      "e5993a3c8b3a77ed052a83b80411f76fdbac75b667af428cfc1831b4fbfa8192"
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
