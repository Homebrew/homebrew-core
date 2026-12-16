class Context7Mcp < Formula
  desc "Up-to-date code documentation for LLMs and AI code editors"
  homepage "https://context7.com"
  url "https://registry.npmjs.org/@upstash/context7-mcp/-/context7-mcp-4.9.11.tgz"
  sha256 "cd6816af718c34150425a01aadd5eae33dd3adc7d1416b987281781347301961"
  license "MIT"

  bottle do
    manifest_sha256 "e8d851971a66722ea64a5ce3c17d88f448a75cb9f9e1e0b565f53a11fecfc845"
    sha256 cellar: :any_skip_relocation, all: "5dca822326cf145fc17226d1ee199670b57cbff4011054b14472e995bbad1f29"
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
