class N8nMcp < Formula
  desc "MCP for Claude Desktop, Claude Code, Windsurf, Cursor to build n8n workflows"
  homepage "https://www.n8n-mcp.com/"
  url "https://registry.npmjs.org/n8n-mcp/-/n8n-mcp-2.106.0.tgz"
  sha256 "159936c1c43b36c35a84a10a98a5c7b1e765e867066e8cf7f776835fe94c0c4e"
  license "MIT"

  bottle do
    manifest_sha256 "4a66846741e726bcf6a48d16b15275787157ca4a82bdcdae27a93ce2dd8cecfb"
    sha256 cellar: :any_skip_relocation, all: "f20a3fb540e7cc345c666853a912c1430fd9b5f76f8fa58bec4c35e884f0ae25"
  end

  depends_on "node"

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    json = [
      %Q({"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"homebrew","version":"#{version}"}}}),
      '{"jsonrpc":"2.0","method":"notifications/initialized","params":{}}',
      '{"jsonrpc":"2.0","id":2,"method":"tools/list","params":{}}',
    ].join("\n") + "\n"

    output = pipe_output(bin/"n8n-mcp", json, 0)
    assert_match "\"name\":\"n8n-documentation-mcp\"", output
    assert_match "\"name\":\"search_nodes\"", output
  end
end
