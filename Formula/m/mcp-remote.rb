class McpRemote < Formula
  desc "Remote proxy for Model Context Protocol with OAuth support"
  homepage "https://github.com/geelen/mcp-remote"
  url "https://registry.npmjs.org/mcp-remote/-/mcp-remote-0.17.4.tgz"
  sha256 "c471e54ccadf776bc633ea68c0bb7ead30623acff49b07c1e4f282069b119c16"
  license "MIT"

  bottle do
    manifest_sha256 "15d523dc931e125f651811f55b2a2658cf6373d052309928dada2a0196a9e49b"
    sha256 cellar: :any_skip_relocation, all: "d99826c07eb122d4e3e860e0a69851345f96115417125db1fccb224e081f1307"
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
