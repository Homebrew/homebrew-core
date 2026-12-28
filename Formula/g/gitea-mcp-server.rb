class GiteaMcpServer < Formula
  desc "Interactive with Gitea instances with MCP"
  homepage "https://gitea.com/gitea/gitea-mcp"
  url "https://gitea.com/gitea/gitea-mcp/archive/v1.15.0.tar.gz"
  sha256 "65ba14b06b392e9c3cd42151765404340a9a70bc86f9e77a754aac5d855960b2"
  license "MIT"
  head "https://gitea.com/gitea/gitea-mcp.git", branch: "main"

  bottle do
    manifest_sha256 "e6d9bd6b35b1dffba4676f4bdcf5f6599ac6c5414b4ee5ecfc98e8c165116d09"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5d793ad5cf9d0a6d9802904f2d4a98ba59e0e8b064318c3c08b35424baaab0e7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5d793ad5cf9d0a6d9802904f2d4a98ba59e0e8b064318c3c08b35424baaab0e7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5d793ad5cf9d0a6d9802904f2d4a98ba59e0e8b064318c3c08b35424baaab0e7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1beaf1c451164d60798313a6c0cfca7b659e5b57212424e4c358f9baafd882e1"
    sha256 cellar: :any,                 x86_64_linux:      "d6067b015d093761c4bbd85b3bdaa3bbc682054ffa7f68ff71f58f898702fc17"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}")
  end

  test do
    json = <<~JSON
      {"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26"}}
      {"jsonrpc":"2.0","id":2,"method":"tools/list"}
    JSON

    # Read the reply before closing stdin: 1.7.0 exits non-zero on EOF without flushing
    output = IO.popen("#{bin}/gitea-mcp-server stdio", "r+") do |io|
      io.write json
      io.readline
    end
    assert_match "Gitea MCP Server", output
  end
end
