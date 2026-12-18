class N8nMcp < Formula
  desc "MCP for Claude Desktop, Claude Code, Windsurf, Cursor to build n8n workflows"
  homepage "https://www.n8n-mcp.com/"
  url "https://registry.npmjs.org/n8n-mcp/-/n8n-mcp-2.108.0.tgz"
  sha256 "52e5cb1ddae030f6a4e604384dd1a122833848fdf87003f57f24afde294d3be0"
  license "MIT"

  bottle do
    manifest_sha256 "6fc8d50745aa1e4cd7d87ee52412a62b2925d7f0d2f762cc267997a0fdfd4ed0"
    sha256 cellar: :any_skip_relocation, all: "3d8a71a33fcf1db66e695023a7d1f81835c67fa694154de53e2ffb6ba19c23ed"
  end

  depends_on "node"

  allow_network_access! :build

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
