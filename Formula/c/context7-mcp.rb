class Context7Mcp < Formula
  desc "Up-to-date code documentation for LLMs and AI code editors"
  homepage "https://context7.com"
  url "https://registry.npmjs.org/@upstash/context7-mcp/-/context7-mcp-4.9.16.tgz"
  sha256 "0e6f1114360a197bc967ba7347c136fefe467d6f87529785f3c2bcc39d20b2cd"
  license "MIT"

  bottle do
    manifest_sha256 "26507b7398a87e2c82721fa70bec9be2136f05c11682930a5ddab4d6a1a9f61d"
    sha256 cellar: :any_skip_relocation, all: "b466a6afef6dab3736b8eb2154a52110a0a16d29e6c2618abb8229e2b3b16963"
  end

  depends_on "node"

  allow_network_access! :build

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
