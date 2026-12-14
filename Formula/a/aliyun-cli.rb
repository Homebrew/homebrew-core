class AliyunCli < Formula
  desc "Universal Command-Line Interface for Alibaba Cloud"
  homepage "https://github.com/aliyun/aliyun-cli"
  url "https://github.com/aliyun/aliyun-cli/archive/refs/tags/v3.6.4.tar.gz"
  sha256 "a1e1392c0093e40801dc8872ec485ef071b3449868b78dbb98408486bcb42283"
  license "Apache-2.0"
  head "https://github.com/aliyun/aliyun-cli.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "b4c764816aa79bf5c916f3f0020591ba50a6370856263eedb9d48b60820c38e3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "99e8ab16fbd963c002fdd6d96600b07b16d47ceb86a7ef3a448b2c465a5f9ee6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "99e8ab16fbd963c002fdd6d96600b07b16d47ceb86a7ef3a448b2c465a5f9ee6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "99e8ab16fbd963c002fdd6d96600b07b16d47ceb86a7ef3a448b2c465a5f9ee6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "cdf9d858e1c0be6a01e28a51f8dea9b46619623ca5ff641f43e1e9f31c344683"
    sha256 cellar: :any,                 x86_64_linux:      "081630d8c5d264850a44bb60350219efd34fb881b621ac72f0c10961bd5bc6ac"
  end

  depends_on "go" => :build

  resource "aliyun-openapi-meta" do
    url "https://github.com/aliyun/aliyun-openapi-meta/archive/ac4af8ef6f91fa5171a958d8ed5a9cee5c91644c.tar.gz"
    version "ac4af8ef6f91fa5171a958d8ed5a9cee5c91644c"
    sha256 "81212ee3d6d88ee409332de3246679f4a8f1109ecb5a7ef2807cb496f32128e0"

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
