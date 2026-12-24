class McpPublisher < Formula
  desc "Publisher CLI tool for the Official Model Context Protocol (MCP) Registry"
  homepage "https://github.com/modelcontextprotocol/registry"
  url "https://github.com/modelcontextprotocol/registry/archive/refs/tags/v1.8.42.tar.gz"
  sha256 "7f4efa9985513c2c04306e8c2a8015c9d13accc71a506146586db9932b59285a"
  license "MIT"
  head "https://github.com/modelcontextprotocol/registry.git", branch: "main"

  bottle do
    manifest_sha256 "46205b5272d0da85bf63ff42d7dc93d6c414337733299142e95a3bcf122e2de2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "12d777778ff47724d6bc284545b822646c5c9e528da3ade8b6855b849974f7b8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "12d777778ff47724d6bc284545b822646c5c9e528da3ade8b6855b849974f7b8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "12d777778ff47724d6bc284545b822646c5c9e528da3ade8b6855b849974f7b8"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1e1dcc2619be3925175f3dd1d0f8dd0845c5f50ef71c987f796d0147757b67c4"
    sha256 cellar: :any,                 x86_64_linux:      "7055584c7fbfe89e55123c2b0c5b194bb33b6ef090a8cad7ee1a8861a7ae16a7"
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
