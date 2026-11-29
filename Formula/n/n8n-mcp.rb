class N8nMcp < Formula
  desc "MCP for Claude Desktop, Claude Code, Windsurf, Cursor to build n8n workflows"
  homepage "https://www.n8n-mcp.com/"
  url "https://registry.npmjs.org/n8n-mcp/-/n8n-mcp-2.104.1.tgz"
  sha256 "180e88bdecb760662e3ccdd7532137b1f0fddfb62e8f1e52f10e58a3b8f86291"
  license "MIT"

  bottle do
    manifest_sha256 "7202d2d3bfe4ab21464be55e8004f82c34ae83ed105351083e49d9b9aa791e29"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e05b84ab574dc7aa788d4c34ed3f991b4645106a9490e01568c19d696909e7c7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "27e1a8a5ea22094a0a5e5e8b0e34e279f6282d457ebe393a5f75656c349c07a1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e05b84ab574dc7aa788d4c34ed3f991b4645106a9490e01568c19d696909e7c7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e05b84ab574dc7aa788d4c34ed3f991b4645106a9490e01568c19d696909e7c7"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "e05b84ab574dc7aa788d4c34ed3f991b4645106a9490e01568c19d696909e7c7"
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
