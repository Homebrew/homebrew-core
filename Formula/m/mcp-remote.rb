class McpRemote < Formula
  desc "Remote proxy for Model Context Protocol with OAuth support"
  homepage "https://github.com/geelen/mcp-remote"
  url "https://registry.npmjs.org/mcp-remote/-/mcp-remote-0.20.2.tgz"
  sha256 "5c459f7d0201efe6b10575b9aa28a2d71d3c9ca3ff30e8249e5431c5372dbcf4"
  license "MIT"

  bottle do
    manifest_sha256 "e55feb53b9a0ef0514e73541e719b6a337a5085fb3e67e2a9ff574457e257a17"
    sha256 cellar: :any_skip_relocation, all: "01447dfca34a0e06f1f10616247a14d168809b8cb9cf82c5f5f39c263a9a90e7"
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
