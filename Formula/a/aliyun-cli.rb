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
    manifest_sha256 "90c954528f266dc1b49d105b4c49f965ff72456a579f2b00d949de597ad49da7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5bb530e16b7829876ef0ca5fa47651a013dd3acf56b7f63ad0daec631ad8be92"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5bb530e16b7829876ef0ca5fa47651a013dd3acf56b7f63ad0daec631ad8be92"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5bb530e16b7829876ef0ca5fa47651a013dd3acf56b7f63ad0daec631ad8be92"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b068b4d8f29400c820a92c3776973f0c83e97c6df8fd02ff78f8e356978b3721"
    sha256 cellar: :any,                 x86_64_linux:      "6a1efd08da1fba7798c1709bdc21dab049d0de835e97920c918db94938945d85"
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
