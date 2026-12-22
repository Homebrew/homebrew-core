class NotionMcpServer < Formula
  desc "MCP Server for Notion"
  homepage "https://github.com/makenotion/notion-mcp-server"
  url "https://registry.npmjs.org/@notionhq/notion-mcp-server/-/notion-mcp-server-2.7.0.tgz"
  sha256 "7072aa75a0d2131044cfc129d5525608b44b96d08620ff5dcab6a598d3988441"
  license "MIT"

  bottle do
    manifest_sha256 "89b0326cdee55be8602a323986da750129b75f965f28d4da8d76c95f2538721b"
    sha256 cellar: :any_skip_relocation, all: "9a6a790de03ca7a1a9faedbceca6fe9714dc58b1cae2ca5fbf8c54a004897fb7"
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
