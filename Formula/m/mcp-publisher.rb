class McpPublisher < Formula
  desc "Publisher CLI tool for the Official Model Context Protocol (MCP) Registry"
  homepage "https://github.com/modelcontextprotocol/registry"
  url "https://github.com/modelcontextprotocol/registry/archive/refs/tags/v1.8.65.tar.gz"
  sha256 "f4a74a9ef8b342cfbc8142ea2e16b8485832364394f830c58802b2130b964709"
  license "MIT"
  head "https://github.com/modelcontextprotocol/registry.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "0a63ed58c06a5d1abb5b3b1ceff47fb40ca2f7ce81d4f74f67fb67fb45802d21"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "719f287aec5a8f605c13344cd48aadc9f78a32ce774d0ce5cfda329e0631433a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "719f287aec5a8f605c13344cd48aadc9f78a32ce774d0ce5cfda329e0631433a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "719f287aec5a8f605c13344cd48aadc9f78a32ce774d0ce5cfda329e0631433a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "96362e67bb78a66480c159721b8225b9c211a9abe2013d87c7e3238584b23f73"
    sha256 cellar: :any,                 x86_64_linux:      "eeb51611d219ee1193f4adaa75669fd345e27e344452b8082ba2f07b6e239c18"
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
