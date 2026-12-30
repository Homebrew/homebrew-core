class McpPublisher < Formula
  desc "Publisher CLI tool for the Official Model Context Protocol (MCP) Registry"
  homepage "https://github.com/modelcontextprotocol/registry"
  url "https://github.com/modelcontextprotocol/registry/archive/refs/tags/v1.8.59.tar.gz"
  sha256 "bc7af2a555dc0c48ba8a23eeff028ac334ab6e1c616f6872417cd441464bc3ed"
  license "MIT"
  head "https://github.com/modelcontextprotocol/registry.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "4ab8271c0cab6df31cb9ba3452744ee1b99313739854596d46962d305e0e0747"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cfdcb681a7d6251a670709b4753dd25d2e8339c2bf7dd84ca1ce32c3af173720"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cfdcb681a7d6251a670709b4753dd25d2e8339c2bf7dd84ca1ce32c3af173720"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cfdcb681a7d6251a670709b4753dd25d2e8339c2bf7dd84ca1ce32c3af173720"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b824157d628ad1e2c9309b8692afff5f72f4eb2169b0136530ca8b207957c50e"
    sha256 cellar: :any,                 x86_64_linux:      "bc2e77b173e4d2eda2e4509f100833b6b5cad86012015cd8933bbd38145473e1"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.Version=#{version} -X main.GitCommit=#{tap.user} -X main.BuildTime=#{time.iso8601}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/publisher"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mcp-publisher --version 2>&1")
    assert_match "Created server.json", shell_output("#{bin}/mcp-publisher init")
    assert_match "com.example/mcp-publisher-test-", (testpath/"server.json").read
  end
end
