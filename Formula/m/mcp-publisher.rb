class McpPublisher < Formula
  desc "Publisher CLI tool for the Official Model Context Protocol (MCP) Registry"
  homepage "https://github.com/modelcontextprotocol/registry"
  url "https://github.com/modelcontextprotocol/registry/archive/refs/tags/v1.8.47.tar.gz"
  sha256 "f505f3015a12d978a4ba3d4b9e9c703e0f8dbf701a52bee0d229e3aa29bccd21"
  license "MIT"
  head "https://github.com/modelcontextprotocol/registry.git", branch: "main"

  bottle do
    manifest_sha256 "692be97385867e5ad38e007d1bbc9f839249baf92f9638acc29d0b1d5f79992f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2efe166d654733c7e8fe13582cf594a9839a1eda8912468d67f224e8487946e0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2efe166d654733c7e8fe13582cf594a9839a1eda8912468d67f224e8487946e0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2efe166d654733c7e8fe13582cf594a9839a1eda8912468d67f224e8487946e0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3e2277a24ff8c4ebdea8020c354f51c4d0612199ace5f5cb68907c0231e93dfe"
    sha256 cellar: :any,                 x86_64_linux:      "30c06b9575f59d8f5f99963e6ede8438243b028918a4eeb6cdf5f1e11ca5577a"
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
