class McpPublisher < Formula
  desc "Publisher CLI tool for the Official Model Context Protocol (MCP) Registry"
  homepage "https://github.com/modelcontextprotocol/registry"
  url "https://github.com/modelcontextprotocol/registry/archive/refs/tags/v1.8.24.tar.gz"
  sha256 "3b2851e1bae4889f485a0a8f4e23ca641bee6256d55b654e19719fd81c8ead93"
  license "MIT"
  head "https://github.com/modelcontextprotocol/registry.git", branch: "main"

  bottle do
    manifest_sha256 "7eae7fe2fcfb4656596e341c32a28a7b4297aec51d2bcc4bc5c6093655b92667"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f36404ab4833574b6871530f823e83838130c726c6ab209783882ccf034b9cbb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f36404ab4833574b6871530f823e83838130c726c6ab209783882ccf034b9cbb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f36404ab4833574b6871530f823e83838130c726c6ab209783882ccf034b9cbb"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e4b12e8472378e8e08972428e9aa5981e610f8c469060809e27248639ad3a7f3"
    sha256 cellar: :any,                 x86_64_linux:      "5e638257fcaa2a327dc0a81d44513cf75dd78b11d811a14b461b22f859271063"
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
