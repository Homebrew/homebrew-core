class Context7Mcp < Formula
  desc "Up-to-date code documentation for LLMs and AI code editors"
  homepage "https://context7.com"
  url "https://registry.npmjs.org/@upstash/context7-mcp/-/context7-mcp-4.9.5.tgz"
  sha256 "1f9c16c176d860f05529dcc592d1f3edb52c890ea29536a3f1bb126f71da251e"
  license "MIT"

  bottle do
    manifest_sha256 "0f16d52aa6b1878f9f41672ba2bfee22ab433b0ced02684cee4664ce6aca828c"
    sha256 cellar: :any_skip_relocation, all: "69c5f7b4e5d86e5b4f363dc0f07ec99f306f55cdee81ef2eaf6c1c2b1fb2796c"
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
