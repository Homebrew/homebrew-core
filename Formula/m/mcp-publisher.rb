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
    manifest_sha256 "bfbacb3097b73322f560081f6ab210a2bc26b7c1cf9aca06f0f25f57a58bdcc9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f3dde635a85c828fcfd80366c47be5d1a97a9412db99d2d8df51afa60defce98"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f3dde635a85c828fcfd80366c47be5d1a97a9412db99d2d8df51afa60defce98"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f3dde635a85c828fcfd80366c47be5d1a97a9412db99d2d8df51afa60defce98"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8dc988442a5f3fe0ac4ba8a6f34c261ba5724d482a97735c724d88c83fef456d"
    sha256 cellar: :any,                 x86_64_linux:      "deed6a83d2c1b559172d90cd85700b71f945d9dfccf9fd15a9b431305ff6b833"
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
