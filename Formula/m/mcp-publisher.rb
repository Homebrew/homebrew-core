class McpPublisher < Formula
  desc "Publisher CLI tool for the Official Model Context Protocol (MCP) Registry"
  homepage "https://github.com/modelcontextprotocol/registry"
  url "https://github.com/modelcontextprotocol/registry/archive/refs/tags/v1.8.38.tar.gz"
  sha256 "1c063bc5b7fc73a3259795fd83875587c4671ec8abe922b2fd00abbfe7fe927c"
  license "MIT"
  head "https://github.com/modelcontextprotocol/registry.git", branch: "main"

  bottle do
    manifest_sha256 "5ba7e8211d048caf44e1b8aa5715d88743e3a1d1b099f4b08d15574714876105"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "83af2e4f9f91264ebf852877538356d862f13a9b408397edf07ec696f7f51287"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "83af2e4f9f91264ebf852877538356d862f13a9b408397edf07ec696f7f51287"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "83af2e4f9f91264ebf852877538356d862f13a9b408397edf07ec696f7f51287"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "41c51e5711e78a1218185feee2c9292d6329a09ead0cc5d910f636d31bf1f8c4"
    sha256 cellar: :any,                 x86_64_linux:      "43a2b181fe8d8f5b58d3a1c3761a59c0a6c87b0e838c08a4cc7b5d663d4cdd71"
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
