class Context7Mcp < Formula
  desc "Up-to-date code documentation for LLMs and AI code editors"
  homepage "https://context7.com"
  url "https://registry.npmjs.org/@upstash/context7-mcp/-/context7-mcp-4.9.6.tgz"
  sha256 "c4fa67a0afc30967c0a703e81da69e756855b4e91c3e4a3c67d58b18e315b54d"
  license "MIT"

  bottle do
    manifest_sha256 "13f8b818849aeee588927865b80602e417c2038daef499af824209c815db00eb"
    sha256 cellar: :any_skip_relocation, all: "6bcfdce51bd11d5eada9f56c1af4b08e3d48c68aa9bcca2636ab54efaf5375b4"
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
