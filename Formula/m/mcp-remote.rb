class McpRemote < Formula
  desc "Remote proxy for Model Context Protocol with OAuth support"
  homepage "https://github.com/geelen/mcp-remote"
  url "https://registry.npmjs.org/mcp-remote/-/mcp-remote-0.18.0.tgz"
  sha256 "8cd3aa9b167d29a5d92a468d36645094d470cfbf18126abae58b5f106d37d695"
  license "MIT"

  bottle do
    manifest_sha256 "ef4bd30623c81c83754ddd6b76e875a28773e723eb289e130f8d0b665b6d73e8"
    sha256 cellar: :any_skip_relocation, all: "b7999efb1ee50cb70c58d7ecd8e27129325a1c12d882d1e03b099a16b8a62445"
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
