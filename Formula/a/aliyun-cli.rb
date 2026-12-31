class AliyunCli < Formula
  desc "Universal Command-Line Interface for Alibaba Cloud"
  homepage "https://github.com/aliyun/aliyun-cli"
  url "https://github.com/aliyun/aliyun-cli/archive/refs/tags/v3.7.8.tar.gz"
  sha256 "ffa1d0ec7d30e6b872c903d08bb0de9a077c0db4a468d86b130ca884a741604a"
  license "Apache-2.0"
  head "https://github.com/aliyun/aliyun-cli.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "0dbcbaca91d1dcac38a93dead5adb629e5e41998181b5ffa04b942a641b99084"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "33314b4ef107ac5e41fec981a9d88b945407a694c43d623ed627809bee7e59ed"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "33314b4ef107ac5e41fec981a9d88b945407a694c43d623ed627809bee7e59ed"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "33314b4ef107ac5e41fec981a9d88b945407a694c43d623ed627809bee7e59ed"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b0a265c56654bb0e53bf9243ed764c309798e209be5098e698594c5388669183"
    sha256 cellar: :any,                 x86_64_linux:      "9350422cf16b7e7d5f047e6489fffbab01c9ce1d79b3e6174a9e884432cb0111"
  end

  depends_on "go" => :build

  resource "aliyun-openapi-meta" do
    url "https://github.com/aliyun/aliyun-openapi-meta/archive/740e4bc8d184405ec6924250c785e8ae710260a3.tar.gz"
    version "740e4bc8d184405ec6924250c785e8ae710260a3"
    sha256 "9048c0631ae6e98e23ad6a4fd148ebcce0d79084507afff8fe992b86a8625adb"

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
