class Context7Mcp < Formula
  desc "Up-to-date code documentation for LLMs and AI code editors"
  homepage "https://context7.com"
  url "https://registry.npmjs.org/@upstash/context7-mcp/-/context7-mcp-4.9.7.tgz"
  sha256 "2cc7367ccf782a0054eb344d9b523fe080092b0237d59c2fb7fec53741d47214"
  license "MIT"

  bottle do
    manifest_sha256 "ff436da0b534b95d838ef7027b1e4bc70909a4292ec5b11f2b0c5560a33bdf1a"
    sha256 cellar: :any_skip_relocation, all: "ac3a9315405e3493b7548fb162038b72c99c8153e736e7fa33c8885f88f75ede"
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
