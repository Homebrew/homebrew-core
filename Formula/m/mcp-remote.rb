class McpRemote < Formula
  desc "Remote proxy for Model Context Protocol with OAuth support"
  homepage "https://github.com/geelen/mcp-remote"
  url "https://registry.npmjs.org/mcp-remote/-/mcp-remote-0.18.3.tgz"
  sha256 "3896176c253f8c6e9b7651ad0b39efc17782baa7927ff73e1b19a29dd8dbcffe"
  license "MIT"

  bottle do
    manifest_sha256 "b78b8d3b48db2157ca0993384c6b3d2cbaea8d44faa1994646bd445e5ca9c8f2"
    sha256 cellar: :any_skip_relocation, all: "473b98bf54bcf4be81529a933ac1ba2a86db866185af615c3b4815e3208572f6"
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
