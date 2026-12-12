class Context7Mcp < Formula
  desc "Up-to-date code documentation for LLMs and AI code editors"
  homepage "https://context7.com"
  url "https://registry.npmjs.org/@upstash/context7-mcp/-/context7-mcp-4.9.9.tgz"
  sha256 "292f154d390ac390390de5d4c4a26bc58134c5bcfcc3d68cd551f9564b8edd5d"
  license "MIT"

  bottle do
    manifest_sha256 "5210972c12e4c91a99416395700e4b21024b060c5a7cd5b49e5823f865739798"
    sha256 cellar: :any_skip_relocation, all: "27dcae192fa85792dac09a9017bf708fd8a82d641641c269bf46db9933cc6211"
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
