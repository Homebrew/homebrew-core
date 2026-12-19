class McpPublisher < Formula
  desc "Publisher CLI tool for the Official Model Context Protocol (MCP) Registry"
  homepage "https://github.com/modelcontextprotocol/registry"
  url "https://github.com/modelcontextprotocol/registry/archive/refs/tags/v1.8.41.tar.gz"
  sha256 "9d63bd90fb9b53b2d55c96877571556c4f6579ce389238c9c2e261d1e57db3ca"
  license "MIT"
  head "https://github.com/modelcontextprotocol/registry.git", branch: "main"

  bottle do
    manifest_sha256 "651a2b9535a4037fbfe8ba8555f291cadfc425e35d0a0af0865c1421477bb509"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "441670aab6ca05da7ad2318c6a62a6a902fcdec5d12d3f8df5745c3e68857846"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "441670aab6ca05da7ad2318c6a62a6a902fcdec5d12d3f8df5745c3e68857846"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "441670aab6ca05da7ad2318c6a62a6a902fcdec5d12d3f8df5745c3e68857846"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "499f2969e6d2fd47fca1fc8217c5bc5e39b2bf27ffad6136b30dd5d2ead0033d"
    sha256 cellar: :any,                 x86_64_linux:      "63d1958b0431e114fcfa00f896f00debf0127299e7c5d1625497f1b7bc730db7"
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
