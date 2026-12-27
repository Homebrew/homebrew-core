class McpGrafana < Formula
  desc "MCP server for Grafana"
  homepage "https://github.com/grafana/mcp-grafana"
  url "https://github.com/grafana/mcp-grafana/archive/refs/tags/v2.10.0.tar.gz"
  sha256 "71a5043934aba67fbb68b8646ca67dd11b616a41d8201e51765c1dfa46a282dd"
  license "Apache-2.0"
  head "https://github.com/grafana/mcp-grafana.git", branch: "main"

  bottle do
    manifest_sha256 "c49ef79658fba0281ed26ea2bcb8fdab7e29e953a3c0fde87efc0cae3e8591f1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "034d14c655434c78cc6188bc21efa901bd2c1c73909a627d977ef9d7dcb9aef0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c3da07cf77244da8ceaa2808de1095823336a0987600d3ce5364c6616c20ca52"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f2958a3de92cd55ef83bfa07cb7f9550409bd49ce390661bcb6d2d6b57f04567"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "83ecb928e6ca08f15089cc6cdb9b03963563414a227fce9135fdd6721f71f549"
    sha256 cellar: :any,                 x86_64_linux:      "b7563632c133e4d04137426eba1b41a5641d11adadb14fdcebbbed8774c8a78b"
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
