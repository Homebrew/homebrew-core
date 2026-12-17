class AliyunCli < Formula
  desc "Universal Command-Line Interface for Alibaba Cloud"
  homepage "https://github.com/aliyun/aliyun-cli"
  url "https://github.com/aliyun/aliyun-cli/archive/refs/tags/v3.6.7.tar.gz"
  sha256 "c8d04dce31a600cce30d1ca8b9fb0e06c68d68ed960d4a5982fbeec547a30433"
  license "Apache-2.0"
  head "https://github.com/aliyun/aliyun-cli.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "1c7be56646245df1769723b0a6eec76ff8d5b08344ce1c6adef6ab330743480f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4e56851361657a7e5b22c374b1093ccb7e00270666d2dc5071dca09f2ed246ab"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4e56851361657a7e5b22c374b1093ccb7e00270666d2dc5071dca09f2ed246ab"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4e56851361657a7e5b22c374b1093ccb7e00270666d2dc5071dca09f2ed246ab"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "26f603ce2476d377d5ba5104c9810cfd7ee9c12b3150d9769c02da50d37e7499"
    sha256 cellar: :any,                 x86_64_linux:      "5679ed9013bfdc6968b6585f84048c9faf85130d7ecfdad1b8a1371ad258b04f"
  end

  depends_on "go" => :build

  resource "aliyun-openapi-meta" do
    url "https://github.com/aliyun/aliyun-openapi-meta/archive/aeefa2238d97887bc998f6f446633e61ac87eeef.tar.gz"
    version "aeefa2238d97887bc998f6f446633e61ac87eeef"
    sha256 "eed340b17a7b610b32fb1bbe7ec97981c009997a1ff83cc39f528e2c378ab339"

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
