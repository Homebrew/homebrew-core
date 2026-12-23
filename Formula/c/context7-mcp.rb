class Context7Mcp < Formula
  desc "Up-to-date code documentation for LLMs and AI code editors"
  homepage "https://context7.com"
  url "https://registry.npmjs.org/@upstash/context7-mcp/-/context7-mcp-4.9.17.tgz"
  sha256 "ceeefda7c158192ebd4ad62f7f14a5ce2757100e0d6a7cdac50e7da7c3119739"
  license "MIT"

  bottle do
    manifest_sha256 "fb6183b5740ce691ad2624bc91e35f808bf40dfa4e49b147420a7a1641248747"
    sha256 cellar: :any_skip_relocation, all: "8e8617add3e90cc6ae6a2cbada535739fd685057fd6928573c96e772b64bdfd7"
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
