class Context7Mcp < Formula
  desc "Up-to-date code documentation for LLMs and AI code editors"
  homepage "https://context7.com"
  url "https://registry.npmjs.org/@upstash/context7-mcp/-/context7-mcp-4.9.22.tgz"
  sha256 "93383d2caf58f1c9a2156361b2486bbd186ddd6d4080dcbc5667e950a8bbcf40"
  license "MIT"

  bottle do
    manifest_sha256 "9999b39be9dd9474ab2100c0925db6d3f4e4300f6fc5d6976f19087f5585b191"
    sha256 cellar: :any_skip_relocation, all: "f70f5c04f8ee14525c958e9a408226d7fe734ff6c57be8459f0f9a340c91fb28"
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
