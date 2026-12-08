class McpGrafana < Formula
  desc "MCP server for Grafana"
  homepage "https://github.com/grafana/mcp-grafana"
  url "https://github.com/grafana/mcp-grafana/archive/refs/tags/v2.6.0.tar.gz"
  sha256 "16794697ca669fa6e1f71fe4396287349cbc162acd7e0f857b8641e199d3d184"
  license "Apache-2.0"
  head "https://github.com/grafana/mcp-grafana.git", branch: "main"

  bottle do
    manifest_sha256 "07a8033650286a1638aff84e559f3bc7488aa8514b2d422b7a2444876c19b0be"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "13a8330e20b912d7eca44e7f122f7add16087b91c4222527ef93ab9ac385a7be"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "51766d3b338c03b20178b0a9028b86539f1d67593f04d890d80625f8147fb6a6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "61f55c42537ffec82bebe7a38e87cad0bf10f757f01c37eeefb4a57a75bef6e1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "efef19c3ab480e4cb3fba90af0ad43249f42039d64fd45c32281742fad84e2b0"
    sha256 cellar: :any,                 x86_64_linux:      "edf71496df05d0653550186a36499e3967327d2ec9179c05866c75d0690fe90c"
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
