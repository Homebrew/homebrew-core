class AirtableMcpServer < Formula
  desc "MCP Server for Airtable"
  homepage "https://github.com/domdomegg/airtable-mcp-server"
  url "https://registry.npmjs.org/airtable-mcp-server/-/airtable-mcp-server-2.1.2.tgz"
  sha256 "e9000aa3d1f7d8524a38d30a2f33a88a3e241ffefb9402745e1c086c406a6d87"
  license "MIT"

  bottle do
    manifest_sha256 "7eb5c28f6d9673d3d6f81a2ac317c2ab50f8e8cb87284f1b7dc1273d7b018d2b"
    sha256 cellar: :any_skip_relocation, all: "326b8a278f40c6292c3e4dcb467f90f7e548868771dd3665fee61bf6cc737720"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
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
