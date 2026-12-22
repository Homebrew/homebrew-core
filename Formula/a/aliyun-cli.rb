class AliyunCli < Formula
  desc "Universal Command-Line Interface for Alibaba Cloud"
  homepage "https://github.com/aliyun/aliyun-cli"
  url "https://github.com/aliyun/aliyun-cli/archive/refs/tags/v3.7.2.tar.gz"
  sha256 "d5fc673e9e6288139da38aae803bd409c96fb7b7dd1820fda2436212e1a5f0f9"
  license "Apache-2.0"
  head "https://github.com/aliyun/aliyun-cli.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "dceb0bcb4513f3e36ca4f005c9a01a651c22b427061a54b759cd8ddb9e9cef5b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "55eb6b1f1049f55232ee262de5b95bb6a174e406fe19ff3cc2269e1d6f99e4e6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "55eb6b1f1049f55232ee262de5b95bb6a174e406fe19ff3cc2269e1d6f99e4e6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "55eb6b1f1049f55232ee262de5b95bb6a174e406fe19ff3cc2269e1d6f99e4e6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "de8e8968e2bb62f66de49c5c8ae7fa74366e3729674abd9404ecbe0c983bd3b9"
    sha256 cellar: :any,                 x86_64_linux:      "64567c325eec63aa5b7d28f806ed0020c2b660c05388e7619fd843446b15afe9"
  end

  depends_on "go" => :build

  resource "aliyun-openapi-meta" do
    url "https://github.com/aliyun/aliyun-openapi-meta/archive/94df71d0eac14f54c76d9355f234c7fbb93b11ac.tar.gz"
    version "94df71d0eac14f54c76d9355f234c7fbb93b11ac"
    sha256 "2d3bf4dadf9f1b03c2ae44c94ada8907efbd8a6f9229fdb3644361b7f3c8a733"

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
