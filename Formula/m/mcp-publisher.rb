class McpPublisher < Formula
  desc "Publisher CLI tool for the Official Model Context Protocol (MCP) Registry"
  homepage "https://github.com/modelcontextprotocol/registry"
  url "https://github.com/modelcontextprotocol/registry/archive/refs/tags/v1.8.33.tar.gz"
  sha256 "04dfb2357e35acd7bbb9fdc5759f6d8ea7dd35be57c7006e4ee35c17f0fe3e2c"
  license "MIT"
  head "https://github.com/modelcontextprotocol/registry.git", branch: "main"

  bottle do
    manifest_sha256 "146167185c7a4573607127ba924a4b89a0c29ab7b467d54ab0db7111adb1035f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "28ad041f746caa734db39909cf2fcb00a20476e53848f02af7b6e8dfc1a8f156"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "28ad041f746caa734db39909cf2fcb00a20476e53848f02af7b6e8dfc1a8f156"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "28ad041f746caa734db39909cf2fcb00a20476e53848f02af7b6e8dfc1a8f156"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f8fd0bae1fa6f7029ab0cd6382243f94c5749472b1e580d841b39696cbc9839b"
    sha256 cellar: :any,                 x86_64_linux:      "6855be21b40617bcf2c0b8362ba76750ef33a12438e7a7161e014e7fb55dd81a"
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
