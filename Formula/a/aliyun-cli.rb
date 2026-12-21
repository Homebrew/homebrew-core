class AliyunCli < Formula
  desc "Universal Command-Line Interface for Alibaba Cloud"
  homepage "https://github.com/aliyun/aliyun-cli"
  url "https://github.com/aliyun/aliyun-cli/archive/refs/tags/v3.7.1.tar.gz"
  sha256 "ff7ced9d936354539a0c50c44b7f3608f001119ef3cc6b525ef60688b84b1d13"
  license "Apache-2.0"
  head "https://github.com/aliyun/aliyun-cli.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "77fafda4589875e48df80e37147a89f9bf855bf595245d3020c2e5c6672a81e8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "03a192546a3cbc0fbf26b5e1318ca38928bc5209f6c933e968e063ad95bd1897"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "03a192546a3cbc0fbf26b5e1318ca38928bc5209f6c933e968e063ad95bd1897"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "03a192546a3cbc0fbf26b5e1318ca38928bc5209f6c933e968e063ad95bd1897"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e105bd486a5a554d21cf3c606c4e6c08f2bc5ab9052a568cf2b9fdf9da84ca25"
    sha256 cellar: :any,                 x86_64_linux:      "4212ea5a64dd4931de819acba1df79fd8ebfa7ce3269f9b8ee721e77946cfee1"
  end

  depends_on "go" => :build

  resource "aliyun-openapi-meta" do
    url "https://github.com/aliyun/aliyun-openapi-meta/archive/4caa0f14896cdd7f7857d96e44b9f58c502bc95a.tar.gz"
    version "4caa0f14896cdd7f7857d96e44b9f58c502bc95a"
    sha256 "d0f3930e0c1d61b25e9d0eddaa451fde5b5467967dae8cee5bb42e6f1970bca5"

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
