class McpPublisher < Formula
  desc "Publisher CLI tool for the Official Model Context Protocol (MCP) Registry"
  homepage "https://github.com/modelcontextprotocol/registry"
  url "https://github.com/modelcontextprotocol/registry/archive/refs/tags/v1.8.30.tar.gz"
  sha256 "8f0490a8d686ed63eb0943520812d58273a147bfd2818b97c4b918bc278697f5"
  license "MIT"
  head "https://github.com/modelcontextprotocol/registry.git", branch: "main"

  bottle do
    manifest_sha256 "19e28cdcd6ba9187b2c2509c48cbef976f8700422aff5dd5260523d6a9c3913a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d2c32e8c6cd87aa761748b58358cfd89b95a224aa49a852d50b10b8f0118f791"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d2c32e8c6cd87aa761748b58358cfd89b95a224aa49a852d50b10b8f0118f791"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d2c32e8c6cd87aa761748b58358cfd89b95a224aa49a852d50b10b8f0118f791"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "810533b1d3ef1fb122eeed2d67c63a605fe6da0d497b41107b69e5cf5ec71b38"
    sha256 cellar: :any,                 x86_64_linux:      "504f4784cfa38d37f793ceba05ae164dd150a080985460aa99980f8808e778ee"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.Version=#{version} -X main.GitCommit=#{tap.user} -X main.BuildTime=#{time.iso8601}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/publisher"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mcp-publisher --version 2>&1")
    assert_match "Created server.json", shell_output("#{bin}/mcp-publisher init")
    assert_match "com.example/mcp-publisher-test-", (testpath/"server.json").read
  end
end
