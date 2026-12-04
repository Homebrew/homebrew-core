class N8nMcp < Formula
  desc "MCP for Claude Desktop, Claude Code, Windsurf, Cursor to build n8n workflows"
  homepage "https://www.n8n-mcp.com/"
  url "https://registry.npmjs.org/n8n-mcp/-/n8n-mcp-2.105.0.tgz"
  sha256 "ceb59d299e0b6b3dd4cb5391bc2ace4cc6ebb555fe7d1fb0fa2a5e3bd2f695d6"
  license "MIT"

  bottle do
    manifest_sha256 "5a566d769bf72826c5ac07ffaf65e1f4e3cb8f2158790a40abb81c88aa0d967a"
    sha256 cellar: :any_skip_relocation, all: "079e9d57bcbc156669cc23683a37a3b2cb761ebb18649bdfd31706d9b321469d"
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
