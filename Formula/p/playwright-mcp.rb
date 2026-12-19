class PlaywrightMcp < Formula
  desc "MCP server for Playwright"
  homepage "https://github.com/microsoft/playwright-mcp"
  url "https://registry.npmjs.org/@playwright/mcp/-/mcp-0.0.88.tgz"
  sha256 "65a5a2034dadf3f21950a132027e93d8b88f18237caee0f34eee3d347b09c4a7"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "cacefd193111d2f20c5decc6f404f30c2c7a6bb960c36c27c41df6995398025a"
    sha256 cellar: :any_skip_relocation, all: "57d8bc98dba266d5f57ecccdc6d4724c36cec23b74d2580bd3844588d69d596e"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args(ignore_scripts: false)
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/playwright-mcp --version")

    json = <<~JSON
      {"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"homebrew","version":"#{version}"}}}
      {"jsonrpc":"2.0","method":"notifications/initialized","params":{}}
      {"jsonrpc":"2.0","id":2,"method":"tools/list","params":{}}
    JSON

    assert_match "browser_close", pipe_output(bin/"playwright-mcp", json, 0)
  end
end
