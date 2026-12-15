class AliyunCli < Formula
  desc "Universal Command-Line Interface for Alibaba Cloud"
  homepage "https://github.com/aliyun/aliyun-cli"
  url "https://github.com/aliyun/aliyun-cli/archive/refs/tags/v3.6.5.tar.gz"
  sha256 "9219a4c19fe5eb9ed1fecf23429fd5191abf3a91811d33866078357f46e39037"
  license "Apache-2.0"
  head "https://github.com/aliyun/aliyun-cli.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "e50df73843868f92d223a405d10353b10e42122229ce962caa2c09f8664c1331"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bf471a79c4e28a64791f1bb99b7a44ae9574d7bad49692bad6104e76105eb675"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bf471a79c4e28a64791f1bb99b7a44ae9574d7bad49692bad6104e76105eb675"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bf471a79c4e28a64791f1bb99b7a44ae9574d7bad49692bad6104e76105eb675"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c7413b9ab40d845461c2a9083916aaf2dbb8a21240d972836562250fc7b6919d"
    sha256 cellar: :any,                 x86_64_linux:      "fd7677b2c3c73a689596d961d740d465c5010dff9cb807c92aed4318c2837b4f"
  end

  depends_on "go" => :build

  resource "aliyun-openapi-meta" do
    url "https://github.com/aliyun/aliyun-openapi-meta/archive/52faa391fab76557d26b96d2b9c8e8b01434b6e2.tar.gz"
    version "52faa391fab76557d26b96d2b9c8e8b01434b6e2"
    sha256 "8cb0acf4f342cf5c1838095699b8744c648eb90382dbc95339b4b1739189e68b"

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
