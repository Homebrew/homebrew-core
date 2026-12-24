class McpRemote < Formula
  desc "Remote proxy for Model Context Protocol with OAuth support"
  homepage "https://github.com/geelen/mcp-remote"
  url "https://registry.npmjs.org/mcp-remote/-/mcp-remote-0.19.1.tgz"
  sha256 "da90bb898bcc7a8cc965b7cd16f360cfdbd2a8902de5ab94624416b28ea7abdd"
  license "MIT"

  bottle do
    manifest_sha256 "085b7b58a6292acc1feb10447b80357b147db25cfbae7e81e10a9b7dd5448d9d"
    sha256 cellar: :any_skip_relocation, all: "20cc976363c45ea8fc8690468310757f70dcff0cd9d10c0435c52e0e33286ec4"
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
