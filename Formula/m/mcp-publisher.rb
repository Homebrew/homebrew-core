class McpPublisher < Formula
  desc "Publisher CLI tool for the Official Model Context Protocol (MCP) Registry"
  homepage "https://github.com/modelcontextprotocol/registry"
  url "https://github.com/modelcontextprotocol/registry/archive/refs/tags/v1.8.26.tar.gz"
  sha256 "c49a1a277aa902758c50cb55d178b59118fc505eae95c69b73aad3bbaf53a946"
  license "MIT"
  head "https://github.com/modelcontextprotocol/registry.git", branch: "main"

  bottle do
    manifest_sha256 "8c3c3ed460d7ebf0f60fa9ebabfec0b89b4c80dff2edd7211d3d22ddcf637cdc"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3a3bc58ff3f948ad081b9e7510f6b1ae7a9e967b45c43f927688eee8d732c8a0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3a3bc58ff3f948ad081b9e7510f6b1ae7a9e967b45c43f927688eee8d732c8a0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3a3bc58ff3f948ad081b9e7510f6b1ae7a9e967b45c43f927688eee8d732c8a0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3d536db79bed23acb70ba6dd3a84b552f41c721e7d5080f8a37b6ac51388e0e3"
    sha256 cellar: :any,                 x86_64_linux:      "ed3a2bdbec59b9987d2a27d6a89a7a0e3e2e6447d99516dfe7f57a7a26f61441"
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
