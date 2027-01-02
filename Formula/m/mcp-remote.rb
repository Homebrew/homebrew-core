class McpRemote < Formula
  desc "Remote proxy for Model Context Protocol with OAuth support"
  homepage "https://github.com/geelen/mcp-remote"
  url "https://registry.npmjs.org/mcp-remote/-/mcp-remote-0.21.3.tgz"
  sha256 "7f325f5eee904e5a97926dea1c41ccdb1a08773e49df3fea1651c01de2675b0a"
  license "MIT"

  bottle do
    manifest_sha256 "80007eb91b9ed9c8647a96b5d37c2e8739679d9c9405cbabcd6abf2fd96eda74"
    sha256 cellar: :any_skip_relocation, all: "c96d4ba85dd041b00a5882779385b6c62d252d846dab55ffaa8d9cb16a031363"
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
