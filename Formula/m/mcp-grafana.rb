class McpGrafana < Formula
  desc "MCP server for Grafana"
  homepage "https://github.com/grafana/mcp-grafana"
  url "https://github.com/grafana/mcp-grafana/archive/refs/tags/v2.5.0.tar.gz"
  sha256 "57a4fe92910a64c321ddf98d50f43b8c1aa8cd8b267c088eb7d353b06df37ce8"
  license "Apache-2.0"
  head "https://github.com/grafana/mcp-grafana.git", branch: "main"

  bottle do
    manifest_sha256 "f8bd1e2013163f868f322c2272e3bee444d6539d4731e92b8f8a0e00807e61a2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7ba33de841cde117624665a50b10351b44ee6fe50ba22effe1134809ffef21be"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ea71424e9760600300ca74f098892bd328420bf003823b4aa7b3edeaf5222ec1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ad30d10ceef18a6145f1cda8b64fb860be93f217d259607ebdfb642dcdcc4de3"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d5f7da47581360266e2d0a60dc5c3106cfe13e8d5b26c91ad2d7f488a22a2981"
    sha256 cellar: :any,                 x86_64_linux:      "a263110c9fc9a9f918dc2635b299db3471a6cf194ef625aece1bd85092b54643"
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
