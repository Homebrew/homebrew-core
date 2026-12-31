class McpRemote < Formula
  desc "Remote proxy for Model Context Protocol with OAuth support"
  homepage "https://github.com/geelen/mcp-remote"
  url "https://registry.npmjs.org/mcp-remote/-/mcp-remote-0.21.1.tgz"
  sha256 "e13fa457876399a5c05a00cf4782cef2f38a0eccf311fcaf2b5a9fc4f3e972b7"
  license "MIT"

  bottle do
    manifest_sha256 "fe65d267b00564a4f9295333e24fa9c1d3b08af57dcc2b772bef9d8a92e6f1b5"
    sha256 cellar: :any_skip_relocation, all: "2c415883238ad3e4d50068fd09fd72b4adca981c11ca6935bca9a7628e5dc1a3"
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
