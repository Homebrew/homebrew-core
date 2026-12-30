class AirtableMcpServer < Formula
  desc "MCP Server for Airtable"
  homepage "https://github.com/domdomegg/airtable-mcp-server"
  url "https://registry.npmjs.org/airtable-mcp-server/-/airtable-mcp-server-2.1.1.tgz"
  sha256 "c587d3b7aaf8c87a0664749cb96656dfb5d14e78a243ae1e25a5a92688e04492"
  license "MIT"

  bottle do
    manifest_sha256 "453bc3e33729416580d5e4b139e86ebd4f8095e9f14f9004593dea8e41e40064"
    sha256 cellar: :any_skip_relocation, all: "d24971371d2915ac0d500ef66270013a71c1ae57e63501aa449335931e20fe2a"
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
