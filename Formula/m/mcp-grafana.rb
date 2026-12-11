class McpGrafana < Formula
  desc "MCP server for Grafana"
  homepage "https://github.com/grafana/mcp-grafana"
  url "https://github.com/grafana/mcp-grafana/archive/refs/tags/v2.8.0.tar.gz"
  sha256 "8f84ce0d0b98122f990257435b87a28bf88e0c51552f6a10111b9668fbca0e95"
  license "Apache-2.0"
  head "https://github.com/grafana/mcp-grafana.git", branch: "main"

  bottle do
    manifest_sha256 "f20bf8b17a3eb5d17063d43e5d8c9788509f5c95cab18abfecd0777ca172515b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6da80414abd092f89e87b8548689f1ab8bced790bada60d0b0cb32e3ce732a9d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e4f95e2635bdc70de3f76936201247681ea79a90b515744f3485e3eef8fe01d2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0234199d4c16db7989e5d18d5d6dd6e1653555dcd7e49afe352a74eef654b1e2"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "33a080ed5672bfb15e4aec91ea87ffa8d51527eb29cdcd1433f9b99a681afe64"
    sha256 cellar: :any,                 x86_64_linux:      "2311eb04271db6d1081cfba4a2c9b776ccf171ef5ddbfa3f22a999244e484be4"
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
