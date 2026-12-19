class Context7Mcp < Formula
  desc "Up-to-date code documentation for LLMs and AI code editors"
  homepage "https://context7.com"
  url "https://registry.npmjs.org/@upstash/context7-mcp/-/context7-mcp-4.9.14.tgz"
  sha256 "5e6a33a996f184fcfa7859c9de3c73e26d8c719140a907e1bba47ab0dca2984b"
  license "MIT"

  bottle do
    manifest_sha256 "cee74736b5fbc4a3dbe40fcf6afc7421273d8c57fb58ff6177422f9fb671bc17"
    sha256 cellar: :any_skip_relocation, all: "bb4579e5deb4a2a0e8adb7a60525f5509bef9d9575bfccf26ec1c17c20188b8d"
  end

  depends_on "node"

  deny_network_access!

  def fetch
    system "npm", "install", *std_npm_args(prefix: Dir.mktmpdir)
  end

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
