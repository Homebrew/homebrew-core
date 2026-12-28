class McpPublisher < Formula
  desc "Publisher CLI tool for the Official Model Context Protocol (MCP) Registry"
  homepage "https://github.com/modelcontextprotocol/registry"
  url "https://github.com/modelcontextprotocol/registry/archive/refs/tags/v1.8.46.tar.gz"
  sha256 "640a6ddce47dff770e4f6ab753ce67651cc88c45d902fdf4a8655135b8be8538"
  license "MIT"
  head "https://github.com/modelcontextprotocol/registry.git", branch: "main"

  bottle do
    manifest_sha256 "b9a12eaece49069f63f6fff2bbb93cd40efe7ac9fd364761a8a1b19f175fc810"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b9c555fe53a0a96c3d10bda5218d5f0d543c241869193b2d209b30487a901451"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b9c555fe53a0a96c3d10bda5218d5f0d543c241869193b2d209b30487a901451"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b9c555fe53a0a96c3d10bda5218d5f0d543c241869193b2d209b30487a901451"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0884ba4088b8d6e350851781891a7b98bbcab65ea672e3b526300259f8ee901e"
    sha256 cellar: :any,                 x86_64_linux:      "7bc2f3db69032876909cd0e7c0ee5dec880a18dfbc83bac8b03d544d9bd3f7bd"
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
