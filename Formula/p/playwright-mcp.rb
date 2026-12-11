class PlaywrightMcp < Formula
  desc "MCP server for Playwright"
  homepage "https://github.com/microsoft/playwright-mcp"
  url "https://registry.npmjs.org/@playwright/mcp/-/mcp-0.0.86.tgz"
  sha256 "a72b824664ebf803f3ae57ad9500a50ede12af44203482e74bcc64f9149d6ea1"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "fb9141efc316cb6ce232214473bfb3e66f04838f5dae7d1caba02cdf490a20cb"
    sha256 cellar: :any_skip_relocation, all: "9780efa804fc1879d188e06be7ef77a7f6f59d28e6823000b479a73dcc3d0130"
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
