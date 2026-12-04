class McpRemote < Formula
  desc "Remote proxy for Model Context Protocol with OAuth support"
  homepage "https://github.com/geelen/mcp-remote"
  url "https://registry.npmjs.org/mcp-remote/-/mcp-remote-0.17.4.tgz"
  sha256 "c471e54ccadf776bc633ea68c0bb7ead30623acff49b07c1e4f282069b119c16"
  license "MIT"

  bottle do
    manifest_sha256 "3db5948b8049b602c643dd510be61d1e7af92c4c2511839f588227f9ad5fde59"
    sha256 cellar: :any_skip_relocation, all: "570c9fe387065e7ce14b6fd7635615e3e0527c6ad8e67e0d1d3782f4e3f5a8bc"
  end

  depends_on "node"

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match "Using transport strategy: http-first",
      shell_output("#{bin}/mcp-remote https://mcp.example.com/mcp 2>&1", 1)
  end
end
