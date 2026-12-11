class McpGrafana < Formula
  desc "MCP server for Grafana"
  homepage "https://github.com/grafana/mcp-grafana"
  url "https://github.com/grafana/mcp-grafana/archive/refs/tags/v2.7.0.tar.gz"
  sha256 "1044789f07974b40f39e7edf42d03ca19b30b88d546765809d9a29d9dd307034"
  license "Apache-2.0"
  head "https://github.com/grafana/mcp-grafana.git", branch: "main"

  bottle do
    manifest_sha256 "8eb2802d45d2e2ff9dcc5201214b053b18bbe6b5622a5cb9b4651e2d769e69b3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3279d440fc333b2bd7892e75323be66eb68a8dceccf314e75d8ea4c1f2ee7a2c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "64b71f845530f06c62d3c525164703470fecbc1bfff788ff26f7caf1f90ce776"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "26541a3dfd58b74df85340e8d32ced5bb0d48051a89eab207174bfbc96adae86"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d3fcd2fa1b2d9c7b48b4354cf1d9f3bf828f9849ef5c02ec377b4bf4b6957758"
    sha256 cellar: :any,                 x86_64_linux:      "4c61c47aee08d4ae7c68643898ba5fd90f25487a1e3fcc0b8a8bc84cb378e6e0"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: :goreleaser), "./cmd/mcp-grafana"
  end

  test do
    IO.popen([bin/"mcp-grafana", "--usage-stats=disabled"], "r+") do |pipe|
      Timeout.timeout(30) do
        pipe.puts JSON.generate(jsonrpc: "2.0", id: 1, method: "initialize", params: {
          protocolVersion: "2025-03-26", capabilities: {}, clientInfo: { name: "homebrew", version: "1.0" }
        })
        response = JSON.parse(pipe.readline)
        assert_equal 1, response.fetch("id")
        assert_match "This server provides access to your Grafana instance and the surrounding ecosystem",
                     response.fetch("result").fetch("instructions")

        pipe.puts JSON.generate(jsonrpc: "2.0", method: "notifications/initialized")
        pipe.puts JSON.generate(jsonrpc: "2.0", id: 2, method: "tools/list")
        response = JSON.parse(pipe.readline)
        assert_equal 2, response.fetch("id")
        tools = response.fetch("result").fetch("tools").map { |tool| tool.fetch("name") }
        assert_includes tools, "list_datasources"
        assert_includes tools, "query_prometheus"
      end
    end
  end
end
