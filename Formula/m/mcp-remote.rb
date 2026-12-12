class McpRemote < Formula
  desc "Remote proxy for Model Context Protocol with OAuth support"
  homepage "https://github.com/geelen/mcp-remote"
  url "https://registry.npmjs.org/mcp-remote/-/mcp-remote-0.18.1.tgz"
  sha256 "d5530db54e8d69ac67cfe165851e84fb9bab2cb75b6208fa4e78c3d41e1ef025"
  license "MIT"

  bottle do
    manifest_sha256 "a8402db0aa4ec7deaeb6df8676e05be197c24a6b5e80bd6a989a87b734edeede"
    sha256 cellar: :any_skip_relocation, all: "0569a3c4d9c1a9ecbf6997a0080e5a59ed62854b276e8351e64a8398d905dfde"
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
