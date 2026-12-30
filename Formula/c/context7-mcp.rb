class Context7Mcp < Formula
  desc "Up-to-date code documentation for LLMs and AI code editors"
  homepage "https://context7.com"
  url "https://registry.npmjs.org/@upstash/context7-mcp/-/context7-mcp-4.9.21.tgz"
  sha256 "4a67d69491a1ab3f368ca4ee580e4a4a0603ef97dc461588aa964a276a208d5c"
  license "MIT"

  bottle do
    manifest_sha256 "17d486d088a1f71780cf9dcad3bcdf94d9255e2d8b7dde97ad94a6a7f59e99b1"
    sha256 cellar: :any_skip_relocation, all: "02b290b052e5fb495759ae027403dbfe153dde7e7d3ca00d4f239b66cfbdae2c"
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
