class McpRemote < Formula
  desc "Remote proxy for Model Context Protocol with OAuth support"
  homepage "https://github.com/geelen/mcp-remote"
  url "https://registry.npmjs.org/mcp-remote/-/mcp-remote-0.21.3.tgz"
  sha256 "7f325f5eee904e5a97926dea1c41ccdb1a08773e49df3fea1651c01de2675b0a"
  license "MIT"

  bottle do
    manifest_sha256 "db747b9b5890dd2a29ad96d5cf1aa4a20c7f63b86f6313faa601297ab9f5b394"
    sha256 cellar: :any_skip_relocation, all: "1489025423cfc75694ae9a888f015adf85bd671429ac5eb0d05dc05184004d73"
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
