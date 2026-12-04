class Context7Mcp < Formula
  desc "Up-to-date code documentation for LLMs and AI code editors"
  homepage "https://context7.com"
  url "https://registry.npmjs.org/@upstash/context7-mcp/-/context7-mcp-4.9.3.tgz"
  sha256 "e338dba8f40c6f67a274c66ce5b4a1afb9dcea5da49a06cb106dc4d86f3fc360"
  license "MIT"

  bottle do
    manifest_sha256 "3b7d52a6cba61322d5385ea6c6496c4eebd3d58e5327e44734b0ec70d8411aca"
    sha256 cellar: :any_skip_relocation, all: "c4ed03072fc6c63ebf9f0f3efebf63d93ebf72fce829d80c847f88d2127babc1"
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
