class PrismCli < Formula
  desc "Set of packages for API mocking and contract testing"
  homepage "https://stoplight.io/open-source/prism"
  url "https://registry.npmjs.org/@stoplight/prism-cli/-/prism-cli-5.16.0.tgz"
  sha256 "666ebea18de24d25766c6b0c6f8eaacb0f2fd1e695635d53dd78638c7fe25b89"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "4e45b6a626c2dfb7c676391dad8ddbef965e01109878e24c4788cf0da3705893"
    sha256 cellar: :any_skip_relocation, all: "babed443a850d3e503927c4a436c1532e9ba5cfbd18bde500bb1f233ae8f1883"
  end

  depends_on "node"

  allow_network_access! :test

  def fetch
    system "npm", "install", *std_npm_args(prefix: Dir.mktmpdir)
  end

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    # Remove optional fsevents (for chokidar) to make an all bottle.
    # This was default when scripts were run due to `node-gyp rebuild` failing
    rm_r libexec/"lib/node_modules/@stoplight/prism-cli/node_modules/fsevents" if OS.mac?
  end

  test do
    port = free_port
    with_test_process(
      bin/"prism", "mock", "--port", port.to_s,
      "https://raw.githubusercontent.com/OAI/OpenAPI-Specification/refs/tags/3.1.1/examples/v3.0/petstore.yaml"
    ) do
      system "curl", "--retry", "5", "--retry-connrefused", "http://127.0.0.1:#{port}/pets"

      assert_match version.to_s, shell_output("#{bin}/prism --version")
    end
  end
end
