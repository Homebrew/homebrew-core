class AirtableMcpServer < Formula
  desc "MCP Server for Airtable"
  homepage "https://github.com/domdomegg/airtable-mcp-server"
  url "https://registry.npmjs.org/airtable-mcp-server/-/airtable-mcp-server-2.0.0.tgz"
  sha256 "ad814482a523645bffc7be60e62afb9c940f6c35c9548f2c403644b8a54750ad"
  license "MIT"

  bottle do
    manifest_sha256 "5c4fe918ff2da2fc81cae676d6e498132ccca3d3b739401843582112604c1456"
    sha256 cellar: :any_skip_relocation, all: "0324d5f1e36a92f10add9cc10bfae6b1295322b71580ef470abfe6844983adfb"
  end

  depends_on "node"

  deny_network_access!

  def fetch
    system "npm", "install", *std_npm_args(prefix: Dir.mktmpdir)
  end

  def install
    system "npm", "install", "--offline", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    ENV["AIRTABLE_API_KEY"] = "pat123.abc123"

    json = <<~JSON
      {"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26"}}
      {"jsonrpc":"2.0","id":2,"method":"tools/list"}
    JSON

    output = pipe_output("#{bin}/airtable-mcp-server 2>&1", json, 0)
    assert_match "The name or ID of a view in the table", output
  end
end
