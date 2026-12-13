class McpPublisher < Formula
  desc "Publisher CLI tool for the Official Model Context Protocol (MCP) Registry"
  homepage "https://github.com/modelcontextprotocol/registry"
  url "https://github.com/modelcontextprotocol/registry/archive/refs/tags/v1.8.27.tar.gz"
  sha256 "e94cf00acaebcec36ef7c09ff0bc5dce8e276ab8a592f476568d53a6179ea25e"
  license "MIT"
  head "https://github.com/modelcontextprotocol/registry.git", branch: "main"

  bottle do
    manifest_sha256 "faeb02ad545c61db3690dc7702df56ab6eb0741e07cf4c5697901a0d24a31cb7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "328bc0ba6f5fd1755da3e2f1bdffeb25af917d2052060b2e3bf20f9e9343bc7e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "328bc0ba6f5fd1755da3e2f1bdffeb25af917d2052060b2e3bf20f9e9343bc7e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "328bc0ba6f5fd1755da3e2f1bdffeb25af917d2052060b2e3bf20f9e9343bc7e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5cfaddf943550f90fc03753135529e58c1c8e18fdd52b62f7d2b821e40907c8e"
    sha256 cellar: :any,                 x86_64_linux:      "7ed900f864663ecd4333734670cc79ddbcd255daa8d9974faa739af39939e553"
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
