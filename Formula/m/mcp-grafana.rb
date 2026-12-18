class McpGrafana < Formula
  desc "MCP server for Grafana"
  homepage "https://github.com/grafana/mcp-grafana"
  url "https://github.com/grafana/mcp-grafana/archive/refs/tags/v2.10.0.tar.gz"
  sha256 "71a5043934aba67fbb68b8646ca67dd11b616a41d8201e51765c1dfa46a282dd"
  license "Apache-2.0"
  head "https://github.com/grafana/mcp-grafana.git", branch: "main"

  bottle do
    manifest_sha256 "1e93ebcee9a603f04d08b25ae3f35d9366bfbbe53da7479425aa72f4f128cd6d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4078d43b78e4e0fd4f5e0b475ffe210292225af55c434617c24dff809dab0dac"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "eaa38544af350007eb4d431d3d58b0a0ca988be2fd664d54aa8ebf1e08f5ec36"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "54fe2074df8c27271d6f4ee44e6492849c4890ae8a3f968510b3e8ceddd60c52"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "78321577893129e24d6dcd13ad9ff1b4517c28891aea460e74dcc771d949d7b9"
    sha256 cellar: :any,                 x86_64_linux:      "2832aab2eff664dcb9336375dfbd10a22e8e9db70bea2f1b98e8aa1616e869d2"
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
