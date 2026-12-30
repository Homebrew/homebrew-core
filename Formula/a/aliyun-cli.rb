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
    manifest_sha256 "1886a92a07e068a3b64fdc53ea65dd768e77b553f345b2c73f20da1b93070dee"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e177ffee7e358b1da44053fdaf96a88330d2f834891c27f8bbc795f6224a5a75"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e177ffee7e358b1da44053fdaf96a88330d2f834891c27f8bbc795f6224a5a75"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e177ffee7e358b1da44053fdaf96a88330d2f834891c27f8bbc795f6224a5a75"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "182d7d037598ea0dd6f0288555599b94a4b490d9c37f22dd5014af9db1eb2ba3"
    sha256 cellar: :any,                 x86_64_linux:      "6e1d24c225c3f9fddc3853bb17c562b053b8fc6c4faba04f140dc0489cb04f17"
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
