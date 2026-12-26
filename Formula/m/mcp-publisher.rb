class McpPublisher < Formula
  desc "Publisher CLI tool for the Official Model Context Protocol (MCP) Registry"
  homepage "https://github.com/modelcontextprotocol/registry"
  url "https://github.com/modelcontextprotocol/registry/archive/refs/tags/v1.8.43.tar.gz"
  sha256 "62b76a19a89c353899212f2f064a6fa9d6ccd283f52585f1155ddc973f662f72"
  license "MIT"
  head "https://github.com/modelcontextprotocol/registry.git", branch: "main"

  bottle do
    manifest_sha256 "1c164f63ae73970f806c5ad04e0b719197ac383a28a9d4be5f24c87a6fadd6df"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d9962a59b45ba40d3e7f22d86fb9be23645d533e46dfbf0cd25dddd633193db4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d9962a59b45ba40d3e7f22d86fb9be23645d533e46dfbf0cd25dddd633193db4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d9962a59b45ba40d3e7f22d86fb9be23645d533e46dfbf0cd25dddd633193db4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "cd353bba7474ca148929b6b0a61ca6c9bdf5bd75067c5fd3e86afb12e66b7697"
    sha256 cellar: :any,                 x86_64_linux:      "78cc69dff6e32627ce791361f6bac3a64cce307a5deb36c3e50f7cd5dbfb3e03"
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
