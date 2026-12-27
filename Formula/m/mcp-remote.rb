class McpRemote < Formula
  desc "Remote proxy for Model Context Protocol with OAuth support"
  homepage "https://github.com/geelen/mcp-remote"
  url "https://registry.npmjs.org/mcp-remote/-/mcp-remote-0.19.1.tgz"
  sha256 "da90bb898bcc7a8cc965b7cd16f360cfdbd2a8902de5ab94624416b28ea7abdd"
  license "MIT"

  bottle do
    manifest_sha256 "1dcd3125d3cad01de5c9038d28fee174dfb7b41bd3a6f0bf27e63252bcffdcea"
    sha256 cellar: :any_skip_relocation, all: "68bbf30c7d60f06a06196b27ee57ce02c74bd7c092e54e0035354129b5b5cab2"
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
