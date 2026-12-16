class AliyunCli < Formula
  desc "Universal Command-Line Interface for Alibaba Cloud"
  homepage "https://github.com/aliyun/aliyun-cli"
  url "https://github.com/aliyun/aliyun-cli/archive/refs/tags/v3.6.6.tar.gz"
  sha256 "c1371f8abc4ac96b68052f2483fe44afc3def56ae3324f8821c8c0d981e4e501"
  license "Apache-2.0"
  head "https://github.com/aliyun/aliyun-cli.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "ed8ecd5014a50b8a118cdec5a52d6ab2fe597cfaaac490b4f2074d311b79a729"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "746a9e6d361433eab6b3d0d8d83d39884f2f709fc9c1513d651531038ec0dc32"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "746a9e6d361433eab6b3d0d8d83d39884f2f709fc9c1513d651531038ec0dc32"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "746a9e6d361433eab6b3d0d8d83d39884f2f709fc9c1513d651531038ec0dc32"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "92beb544f33368284a4fb19bb47e09710fe55627d6a8fd0e82f2653ed08d34e2"
    sha256 cellar: :any,                 x86_64_linux:      "92957d5e1ca20c6993724f9afed7c287fe5a101550b764199b3bb2ea5a0375c6"
  end

  depends_on "go" => :build

  resource "aliyun-openapi-meta" do
    url "https://github.com/aliyun/aliyun-openapi-meta/archive/8bf66d26550db93f246074b900baeab4a8fa83de.tar.gz"
    version "8bf66d26550db93f246074b900baeab4a8fa83de"
    sha256 "bb1dc2b0257eabce32f25e55033d7ec59d2c6ca15fe8df15d63a84435a46ad02"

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
