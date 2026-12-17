class Context7Mcp < Formula
  desc "Up-to-date code documentation for LLMs and AI code editors"
  homepage "https://context7.com"
  url "https://registry.npmjs.org/@upstash/context7-mcp/-/context7-mcp-4.9.13.tgz"
  sha256 "f09c2d7cae4dcebb68f05a6282ccb967361e5ccdf84de57922f224a173023c5a"
  license "MIT"

  bottle do
    manifest_sha256 "85bac9f450f1da063698e107fadabbf1a8c925f432062681a52895fffb1aa72d"
    sha256 cellar: :any_skip_relocation, all: "ff8e5542b8be23df640267a3bf6138549b7bf4f6652a04adfd251740cdc5dbb9"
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
