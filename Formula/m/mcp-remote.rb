class McpRemote < Formula
  desc "Remote proxy for Model Context Protocol with OAuth support"
  homepage "https://github.com/geelen/mcp-remote"
  url "https://registry.npmjs.org/mcp-remote/-/mcp-remote-0.20.2.tgz"
  sha256 "5c459f7d0201efe6b10575b9aa28a2d71d3c9ca3ff30e8249e5431c5372dbcf4"
  license "MIT"

  bottle do
    manifest_sha256 "96deec5e7f38766fd2143bf7160180d750acd5bf8f5e8ad9b60cb521b0c3bcfb"
    sha256 cellar: :any_skip_relocation, all: "49479b51ce82219148f7dd724e3241fb28051c740904f7e8222c8dfb403692c8"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match "Using transport strategy: http-first",
      shell_output("#{bin}/mcp-remote https://mcp.example.com/mcp 2>&1", 1)
  end
end
