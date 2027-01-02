class McpPublisher < Formula
  desc "Publisher CLI tool for the Official Model Context Protocol (MCP) Registry"
  homepage "https://github.com/modelcontextprotocol/registry"
  url "https://github.com/modelcontextprotocol/registry/archive/refs/tags/v1.8.69.tar.gz"
  sha256 "5813bc7b77e38b9fb2e98e205f03fdb6eebee24396f37256c8c346a069b83015"
  license "MIT"
  head "https://github.com/modelcontextprotocol/registry.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "9b5afb170571fc67f212d601f021b21b7e109d73b987c2a1614fecfc0f63b2cb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "567684cbb061cf88341bfeca955e9131def2900cf1b97830bb5bc7d954cc866b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "567684cbb061cf88341bfeca955e9131def2900cf1b97830bb5bc7d954cc866b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "567684cbb061cf88341bfeca955e9131def2900cf1b97830bb5bc7d954cc866b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4e806571bc7cd61bc4eda554d3007a24bcc2c263beffcd5b293e0130c5d6a739"
    sha256 cellar: :any,                 x86_64_linux:      "b65cd0fcfb5e0f742e8afc876eaf0982ecf27882034b9792b87f1ee75ac71673"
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
