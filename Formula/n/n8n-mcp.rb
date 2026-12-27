class N8nMcp < Formula
  desc "MCP for Claude Desktop, Claude Code, Windsurf, Cursor to build n8n workflows"
  homepage "https://www.n8n-mcp.com/"
  url "https://registry.npmjs.org/n8n-mcp/-/n8n-mcp-2.109.0.tgz"
  sha256 "4209da8c30c5f2d05b8d5e9ec3f28b0ef92eb11e9352a1ebc9e5bce4bb398f5e"
  license "MIT"

  bottle do
    manifest_sha256 "299acb37e69c274fe7aa1ca905919decc9340fabc38d34651ca9790f9869719d"
    sha256 cellar: :any_skip_relocation, all: "955e9c422804a255fe70ec69ed5e665a2fb9f303991c3df5b685afc78406e909"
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
