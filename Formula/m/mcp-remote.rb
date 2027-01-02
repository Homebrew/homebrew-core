class McpRemote < Formula
  desc "Remote proxy for Model Context Protocol with OAuth support"
  homepage "https://github.com/geelen/mcp-remote"
  url "https://registry.npmjs.org/mcp-remote/-/mcp-remote-0.21.4.tgz"
  sha256 "e699a9f1002a42680019236850fbd5a408f30c0f8734fb0440ab98ec28e070bf"
  license "MIT"

  bottle do
    manifest_sha256 "cd312b9a9b00aecfa0d15651a25eed0899c96d3297eadf6a47445fb8e1fe93df"
    sha256 cellar: :any_skip_relocation, all: "f85d5561292a2c43de3577d0395b5db1e166624cddc86334ec58a17b58380b0e"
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
