class AliyunCli < Formula
  desc "Universal Command-Line Interface for Alibaba Cloud"
  homepage "https://github.com/aliyun/aliyun-cli"
  url "https://github.com/aliyun/aliyun-cli/archive/refs/tags/v3.6.2.tar.gz"
  sha256 "92a388c0469a94eabb4bad8c37e376c61c7021f212d33c9891ac32e0b4d5ffbf"
  license "Apache-2.0"
  head "https://github.com/aliyun/aliyun-cli.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "bcd82b80eeac8ca02fbe0a06390013537e06523bf8998dca66e9fe72e8438f67"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3e8bc51245a81ed66a96eca3299f485917c60577f9cab3baa02bd0e19a7f1e74"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3e8bc51245a81ed66a96eca3299f485917c60577f9cab3baa02bd0e19a7f1e74"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3e8bc51245a81ed66a96eca3299f485917c60577f9cab3baa02bd0e19a7f1e74"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "57aab8d591c848c6bfcec251872285a18bf35a79027097019b3e5419855c444b"
    sha256 cellar: :any,                 x86_64_linux:      "dee4aa009bded0fa9a191d82063e6040c2ddaff31b9232e7d5617e6f23000db8"
  end

  depends_on "go" => :build

  resource "aliyun-openapi-meta" do
    url "https://github.com/aliyun/aliyun-openapi-meta/archive/d8754a527a918480fec497b689e7cbac42ad0f33.tar.gz"
    version "d8754a527a918480fec497b689e7cbac42ad0f33"
    sha256 "707c0793356a2b65e33b0e6f2a93c3d14e71800d00cc10379610a6920dde8c02"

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
