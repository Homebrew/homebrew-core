class Context7Mcp < Formula
  desc "Up-to-date code documentation for LLMs and AI code editors"
  homepage "https://context7.com"
  url "https://registry.npmjs.org/@upstash/context7-mcp/-/context7-mcp-4.9.8.tgz"
  sha256 "fab50d8b2073e7343ceafdf02c7962f5d5041f519358f7e2031148b8bd3cb8af"
  license "MIT"

  bottle do
    manifest_sha256 "e47891eeba905e25cdaa0bebcfd08a9b56d359fed91b1225e9e710f1351ca314"
    sha256 cellar: :any_skip_relocation, all: "8b9a22a6bda2f0aae0f04ace7ff33c8fafdc351138eb5c1245d70dfe5c0695d6"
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
