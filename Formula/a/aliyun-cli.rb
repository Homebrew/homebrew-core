class AliyunCli < Formula
  desc "Universal Command-Line Interface for Alibaba Cloud"
  homepage "https://github.com/aliyun/aliyun-cli"
  url "https://github.com/aliyun/aliyun-cli/archive/refs/tags/v3.7.3.tar.gz"
  sha256 "7449031df65824a734f3ffcb0bc3b1507ebffda349659d3cc01f26688bcf13b0"
  license "Apache-2.0"
  head "https://github.com/aliyun/aliyun-cli.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "dc46184d575b53463adcd113be19391ea088d4e62914419540346c5163ec0d79"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "21993812b2608d4785afd59b1bd445e794645ff6f737eaf4b3d3429893b96406"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "21993812b2608d4785afd59b1bd445e794645ff6f737eaf4b3d3429893b96406"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "21993812b2608d4785afd59b1bd445e794645ff6f737eaf4b3d3429893b96406"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "bbcb1b55a924967861f56eb3a2ffd291118c12a724cb7fb8d2eea1d7bb1acc98"
    sha256 cellar: :any,                 x86_64_linux:      "b1d291d05e63a1809a231be25494d6c74fb5f023f5c19c4982092d07365c9a5d"
  end

  depends_on "go" => :build

  resource "aliyun-openapi-meta" do
    url "https://github.com/aliyun/aliyun-openapi-meta/archive/12b45bbee6ccde637aa0a43bcc4d6c5365e5dd0e.tar.gz"
    version "12b45bbee6ccde637aa0a43bcc4d6c5365e5dd0e"
    sha256 "2173567b5122476a855985383b7db62e6b7cf79d1f59f044be2945d613d4c439"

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
