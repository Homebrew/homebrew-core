class AliyunCli < Formula
  desc "Universal Command-Line Interface for Alibaba Cloud"
  homepage "https://github.com/aliyun/aliyun-cli"
  url "https://github.com/aliyun/aliyun-cli/archive/refs/tags/v3.7.7.tar.gz"
  sha256 "003349fd250bb0d1977a0741bf467d25e9fafd57013aa7d30297290d7895193e"
  license "Apache-2.0"
  head "https://github.com/aliyun/aliyun-cli.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "0ef2fc97f63367e9a5e71742a5ee99ae4ec08526f105c26459b605393893571c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7c0d7a1f1834173a78f5b4ecb3aefbdcebdb5901060eef2f9de5ace9ed54bcd1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7c0d7a1f1834173a78f5b4ecb3aefbdcebdb5901060eef2f9de5ace9ed54bcd1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7c0d7a1f1834173a78f5b4ecb3aefbdcebdb5901060eef2f9de5ace9ed54bcd1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a06d9364f0c2e99d7d0668922e5068815cedb225d506c2653aa2560c28d339c9"
    sha256 cellar: :any,                 x86_64_linux:      "9b86b152186b87fdaa0a6309342b8a425fd20e89f31ed95a63389ed4f952f46f"
  end

  depends_on "go" => :build

  resource "aliyun-openapi-meta" do
    url "https://github.com/aliyun/aliyun-openapi-meta/archive/411170813a1165211199a35ae72fde998bc4e335.tar.gz"
    version "411170813a1165211199a35ae72fde998bc4e335"
    sha256 "06211f9157090108b301da45218fd6e1d9186dd577b6ab2c88836e7194563061"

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
