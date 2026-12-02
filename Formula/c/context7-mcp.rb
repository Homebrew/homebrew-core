class Context7Mcp < Formula
  desc "Up-to-date code documentation for LLMs and AI code editors"
  homepage "https://context7.com"
  url "https://registry.npmjs.org/@upstash/context7-mcp/-/context7-mcp-4.9.2.tgz"
  sha256 "b1a087bdb8b0a99c6870f1660c2c0005a46045bd9e6aeca1705e55b9d6721ff2"
  license "MIT"

  bottle do
    manifest_sha256 "bf7feef49d90db6d71b3b5fc03cb78041682d806f10f11a0677a68bd7d4b2df7"
    sha256 cellar: :any_skip_relocation, all: "7c7bae29c6afc589b499326adf268d3d3c288aa0df1dc73961bc917a93abbf71"
  end

  depends_on "node"

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    json = <<~JSON
      {"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26"}}
      {"jsonrpc":"2.0","id":2,"method":"tools/list"}
    JSON
    output = pipe_output(bin/"context7-mcp", json, 0)
    assert_match "resolve-library-id", output
  end
end
