class AliyunCli < Formula
  desc "Universal Command-Line Interface for Alibaba Cloud"
  homepage "https://github.com/aliyun/aliyun-cli"
  url "https://github.com/aliyun/aliyun-cli/archive/refs/tags/v3.7.6.tar.gz"
  sha256 "fa76d98b7e88f2267a9b19bc762e20890e3c239f5b3c3b919411f10b49e20376"
  license "Apache-2.0"
  head "https://github.com/aliyun/aliyun-cli.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "b0d1ce1ded915df16a7c817759f49fde7a7df562ad6a37740a52fd1498d421de"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7aed1d7cea04963fbf16958cacfb1e0cd13cae3707bc46187e7577ad4d0c96c3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7aed1d7cea04963fbf16958cacfb1e0cd13cae3707bc46187e7577ad4d0c96c3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7aed1d7cea04963fbf16958cacfb1e0cd13cae3707bc46187e7577ad4d0c96c3"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e42b55f6800fbe138c5d9467711043f02d1760ef95f6768e6d648d52e3e64a61"
    sha256 cellar: :any,                 x86_64_linux:      "2f6d414218a5823b1db4c50effc97cb4e1d181c2320afe1a2588cca6e0371e9f"
  end

  depends_on "go" => :build

  resource "aliyun-openapi-meta" do
    url "https://github.com/aliyun/aliyun-openapi-meta/archive/67a082c1c06813b0830f2b74e70a07e90d749388.tar.gz"
    version "67a082c1c06813b0830f2b74e70a07e90d749388"
    sha256 "3e1eedd48a9549f2dcb689a874e7aedf492b115b2eb9c743ec75b274d9798021"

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
