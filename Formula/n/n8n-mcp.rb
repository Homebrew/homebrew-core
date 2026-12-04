class N8nMcp < Formula
  desc "MCP for Claude Desktop, Claude Code, Windsurf, Cursor to build n8n workflows"
  homepage "https://www.n8n-mcp.com/"
  url "https://registry.npmjs.org/n8n-mcp/-/n8n-mcp-2.105.0.tgz"
  sha256 "ceb59d299e0b6b3dd4cb5391bc2ace4cc6ebb555fe7d1fb0fa2a5e3bd2f695d6"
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
