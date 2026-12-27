class McpPublisher < Formula
  desc "Publisher CLI tool for the Official Model Context Protocol (MCP) Registry"
  homepage "https://github.com/modelcontextprotocol/registry"
  url "https://github.com/modelcontextprotocol/registry/archive/refs/tags/v1.8.45.tar.gz"
  sha256 "f364958b3d9a10b42adbc512c6ad4279877ef3f60bc99cc9ed9ac325459c74b4"
  license "MIT"
  head "https://github.com/modelcontextprotocol/registry.git", branch: "main"

  bottle do
    manifest_sha256 "abfdb184379f89326fce7c91a28488f156f35d265900ad7d8c5ae31b5dc2c99a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4aad996737e88f495a2997fadc42057fc2b0241259e82c469c69c3bd0c3afa6b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4aad996737e88f495a2997fadc42057fc2b0241259e82c469c69c3bd0c3afa6b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4aad996737e88f495a2997fadc42057fc2b0241259e82c469c69c3bd0c3afa6b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4867693a2e3aada85cf84aa0cf08a9b0f178698641eddbb81c2f046029163579"
    sha256 cellar: :any,                 x86_64_linux:      "e0d64742a11704bf93a821becd5563ad3adce15c8a4a6deb4f04c8b73cca3fba"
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
