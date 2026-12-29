class Context7Mcp < Formula
  desc "Up-to-date code documentation for LLMs and AI code editors"
  homepage "https://context7.com"
  url "https://registry.npmjs.org/@upstash/context7-mcp/-/context7-mcp-4.9.20.tgz"
  sha256 "f1cff08d1eff17cd2cdf99f41445a77440f0a5321cb88193c703b2ab847d5d5a"
  license "MIT"

  bottle do
    manifest_sha256 "f010b1098de86eddf161a395b2056ff287762d435f650481703ea13e3a5c75e6"
    sha256 cellar: :any_skip_relocation, all: "6d1ddbfe58931ffa80dff539622dc8861ff2720bc280de25e37e79d193f3cc3c"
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
