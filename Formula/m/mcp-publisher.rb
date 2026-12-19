class McpPublisher < Formula
  desc "Publisher CLI tool for the Official Model Context Protocol (MCP) Registry"
  homepage "https://github.com/modelcontextprotocol/registry"
  url "https://github.com/modelcontextprotocol/registry/archive/refs/tags/v1.8.39.tar.gz"
  sha256 "57ff27c577edcd63c3a44da4031df5c1829f0212a96484446f3b7a31e87709b3"
  license "MIT"
  head "https://github.com/modelcontextprotocol/registry.git", branch: "main"

  bottle do
    manifest_sha256 "4b64a7c0e8a2e8b4fc12f010883103509b6116cd5e772fbe7f215243268ea65b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "02b896623a7f76de8b72d6839b60e4f914eac15b22612157dd4c19ab8b63e7a2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "02b896623a7f76de8b72d6839b60e4f914eac15b22612157dd4c19ab8b63e7a2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "02b896623a7f76de8b72d6839b60e4f914eac15b22612157dd4c19ab8b63e7a2"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "84d387d340b5f7dda98d205e942cbe662a09c09f73c08a9340d8c98a2bab131a"
    sha256 cellar: :any,                 x86_64_linux:      "4d54c3b5240d5f8441257e9e773fcd6e2bd7727522b1fdbb773d3f77e2d8a876"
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
