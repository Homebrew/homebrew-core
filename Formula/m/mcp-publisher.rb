class McpPublisher < Formula
  desc "Publisher CLI tool for the Official Model Context Protocol (MCP) Registry"
  homepage "https://github.com/modelcontextprotocol/registry"
  url "https://github.com/modelcontextprotocol/registry/archive/refs/tags/v1.8.52.tar.gz"
  sha256 "ac7ea0945fc0c0053f678d15aae181d6a33c9162af881427d01db39c0d036dd0"
  license "MIT"
  head "https://github.com/modelcontextprotocol/registry.git", branch: "main"

  bottle do
    manifest_sha256 "4c1c3889d846caec242be2b01696bd9e304ae0a72336c7de0eda6e1cc9e79c8d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "91e765feea9581f0528cfd76d61a7401da9f7f4099116a1aa0ecf413a67f6e80"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "91e765feea9581f0528cfd76d61a7401da9f7f4099116a1aa0ecf413a67f6e80"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "91e765feea9581f0528cfd76d61a7401da9f7f4099116a1aa0ecf413a67f6e80"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4b1d3175f201ac2be3723ee9741bd7f28bbaab6c6cc445633084c0483cca8bde"
    sha256 cellar: :any,                 x86_64_linux:      "4c02517cc394b229eac1cc108fd568933fba2cc2d395670eb6bbaea0e3d6bf4a"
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
