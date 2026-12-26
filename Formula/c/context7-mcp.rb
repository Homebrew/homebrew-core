class Context7Mcp < Formula
  desc "Up-to-date code documentation for LLMs and AI code editors"
  homepage "https://context7.com"
  url "https://registry.npmjs.org/@upstash/context7-mcp/-/context7-mcp-4.9.19.tgz"
  sha256 "9e994a0cea9abfa2e87c29353df5c4535fe5bc7e34ac2ce943d9650c01a6af12"
  license "MIT"

  bottle do
    manifest_sha256 "0def5e6cd35188dd6ea6c9b29890fdd096b4d360bb4098c08068cec844793930"
    sha256 cellar: :any_skip_relocation, all: "c22341b5669c27c9b72d0edfc00f0cd4dd831073448ddc0a486ca1cfc4721462"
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
