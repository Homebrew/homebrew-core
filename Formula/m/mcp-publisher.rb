class McpPublisher < Formula
  desc "Publisher CLI tool for the Official Model Context Protocol (MCP) Registry"
  homepage "https://github.com/modelcontextprotocol/registry"
  url "https://github.com/modelcontextprotocol/registry/archive/refs/tags/v1.8.47.tar.gz"
  sha256 "f505f3015a12d978a4ba3d4b9e9c703e0f8dbf701a52bee0d229e3aa29bccd21"
  license "MIT"
  head "https://github.com/modelcontextprotocol/registry.git", branch: "main"

  bottle do
    manifest_sha256 "548ae658e181dfd12a333136a96038590da6ee13c2d4702f467419e7cc60d53d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a4787273b0a1e9a616a0cd3097f76dbce195f6809f6127a093c1bdc6c5e95ac0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a4787273b0a1e9a616a0cd3097f76dbce195f6809f6127a093c1bdc6c5e95ac0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a4787273b0a1e9a616a0cd3097f76dbce195f6809f6127a093c1bdc6c5e95ac0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "732b793aa12d947dacbc6f253d00746c744b33add24ee9c07cc169520701fb0a"
    sha256 cellar: :any,                 x86_64_linux:      "20150bdc3ada006459c73648a124d990d97af8fa1a5f4516351ce3698dd7531e"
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
