class McpPublisher < Formula
  desc "Publisher CLI tool for the Official Model Context Protocol (MCP) Registry"
  homepage "https://github.com/modelcontextprotocol/registry"
  url "https://github.com/modelcontextprotocol/registry/archive/refs/tags/v1.8.23.tar.gz"
  sha256 "3b5e3731721f13d90d1db76cc508a4ab9e8355014246968565281a4976f2d37d"
  license "MIT"
  head "https://github.com/modelcontextprotocol/registry.git", branch: "main"

  bottle do
    manifest_sha256 "05cd333edd81c523a2ee5ffbf155e2f397824e7b4fb7ebdae9a56df5dd907d4d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "851f8882aa5b38e8ba305cfd79407e99143075d3e1739dd4e43ac4c1eda84b82"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "851f8882aa5b38e8ba305cfd79407e99143075d3e1739dd4e43ac4c1eda84b82"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "851f8882aa5b38e8ba305cfd79407e99143075d3e1739dd4e43ac4c1eda84b82"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b88b724a22da8c25fcb91aba329b93fdb8deee317533efda3612028f66820fdd"
    sha256 cellar: :any,                 x86_64_linux:      "25cf8c71db718c0cf5ad3917a7ddf1d1b740b416c1dd238a992fe3d2c0b7cb60"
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
