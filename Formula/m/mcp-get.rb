class McpGet < Formula
  desc "CLI for discovering, installing, and managing MCP servers"
  homepage "https://github.com/michaellatman/mcp-get"
  url "https://registry.npmjs.org/@michaellatman/mcp-get/-/mcp-get-1.0.116.tgz"
  sha256 "9b1c5ab321d15bcf10cb1e27aacd55e428fd7f1fd4c4b3483dcddc4417389ce4"
  license "MIT"

  bottle do
    manifest_sha256 "59be7ec76704fc44cc1b75c1597e915da808d75e7db55b2deceb1f77aa302918"
    sha256 cellar: :any_skip_relocation, all: "437f1d04f354dfd572a891eb46ee55475be918ac4173e32634cb0017e69213cd"
  end

  deprecate! date: "2026-07-08", because: :repo_archived, replacement_formula: "smithery-cli"
  disable! date: "2026-07-08", because: :repo_archived, replacement_formula: "smithery-cli"

  depends_on "node"

  allow_network_access! [:build, :test]

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match "No MCP servers are currently installed", shell_output("#{bin}/mcp-get installed")
  end
end
