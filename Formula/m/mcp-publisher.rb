class McpPublisher < Formula
  desc "Publisher CLI tool for the Official Model Context Protocol (MCP) Registry"
  homepage "https://github.com/modelcontextprotocol/registry"
  url "https://github.com/modelcontextprotocol/registry/archive/refs/tags/v1.8.37.tar.gz"
  sha256 "915ab1554ff7beee7a43cabe7f92a118955336d792777bc077eb65e2950d061b"
  license "MIT"
  head "https://github.com/modelcontextprotocol/registry.git", branch: "main"

  bottle do
    manifest_sha256 "03435d92c425744734fec43084d938a93d28b3996d5a1ab2f18c43802ef73c2a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "092586ca2c5e1e08e6d33a4d5f6865b2b8c88740c4bb0e5ed7e718a94f9df253"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "092586ca2c5e1e08e6d33a4d5f6865b2b8c88740c4bb0e5ed7e718a94f9df253"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "092586ca2c5e1e08e6d33a4d5f6865b2b8c88740c4bb0e5ed7e718a94f9df253"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9dca82ca06cb8a11f8bcefdcc0792f17e7862e183f2a3e535277121b0c21d258"
    sha256 cellar: :any,                 x86_64_linux:      "ee47e6c7dcf9e739ed96270aec7ff4a3bbad1c41d6645b857a38f468578d5a8e"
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
