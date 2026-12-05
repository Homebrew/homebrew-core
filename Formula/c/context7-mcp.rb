class Context7Mcp < Formula
  desc "Up-to-date code documentation for LLMs and AI code editors"
  homepage "https://context7.com"
  url "https://registry.npmjs.org/@upstash/context7-mcp/-/context7-mcp-4.9.4.tgz"
  sha256 "6de32f5f631b17b687f7efde86e25ef0cd06493dafbb5d7ee244eca9134232df"
  license "MIT"

  bottle do
    manifest_sha256 "6994f966268834438013beb0792995f4043dc5db88ce4c2aa1036d5c283abd66"
    sha256 cellar: :any_skip_relocation, all: "e3524e04fc6351b8a8afd1bfe5b2aa454b5b1939f235d587100f54ca486afb7f"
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
