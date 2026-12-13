class NotionMcpServer < Formula
  desc "MCP Server for Notion"
  homepage "https://github.com/makenotion/notion-mcp-server"
  url "https://registry.npmjs.org/@notionhq/notion-mcp-server/-/notion-mcp-server-2.6.2.tgz"
  sha256 "55b25fdd74804a2c012cb2899bb4c54182782971899bcd03eb052473441308b3"
  license "MIT"

  bottle do
    manifest_sha256 "25417cfc8a10efad5eb6e3f5b69066431ee8b33da831b051ba1a86a4a5381408"
    sha256 cellar: :any_skip_relocation, all: "7f63c6de045af10d7bc704eaf4938380438bdeb8fa77a385dc50692a1ad9c269"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    json = <<~JSON
      {"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26"}}
      {"jsonrpc":"2.0","id":2,"method":"tools/list"}
    JSON

    assert_match "Identifier for a Notion data source", pipe_output(bin/"notion-mcp-server", json, 0)
  end
end
