class Context7Mcp < Formula
  desc "Up-to-date code documentation for LLMs and AI code editors"
  homepage "https://context7.com"
  url "https://registry.npmjs.org/@upstash/context7-mcp/-/context7-mcp-4.9.15.tgz"
  sha256 "0ae32260c90f1364e6f718b8759b2ca97f7cfcd48e5a735995d76804782fcd22"
  license "MIT"

  bottle do
    manifest_sha256 "3af39cf63cb3abeb257c1fca2f2ecc956411d2defde7cad1e2851167bc1c9393"
    sha256 cellar: :any_skip_relocation, all: "ab38c9c9ef2a96d22da9d05803332ca45602d4e3e9857429955d035c44b1319d"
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
