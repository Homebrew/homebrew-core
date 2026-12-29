class McpPublisher < Formula
  desc "Publisher CLI tool for the Official Model Context Protocol (MCP) Registry"
  homepage "https://github.com/modelcontextprotocol/registry"
  url "https://github.com/modelcontextprotocol/registry/archive/refs/tags/v1.8.48.tar.gz"
  sha256 "12bd4dc347053cf871431fe4835163f4baddda3b4c434f007f85988a734a562c"
  license "MIT"
  head "https://github.com/modelcontextprotocol/registry.git", branch: "main"

  bottle do
    manifest_sha256 "0723e0f9a9777ec60e75297dc640dbce7585589f7664406a7f0d7d8034cfb149"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "de25dbbc6c0771019429bad3eaa39fc06100e7de280550285bd81f867e9462fe"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "de25dbbc6c0771019429bad3eaa39fc06100e7de280550285bd81f867e9462fe"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "de25dbbc6c0771019429bad3eaa39fc06100e7de280550285bd81f867e9462fe"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "079c1c3caf4d682fa358dd58503128f6b1f992e15dd3fe43dcb78e8dd0cf5f97"
    sha256 cellar: :any,                 x86_64_linux:      "fdef54e7e0fe4c288cee0e84aaebfaf3083abed555c747a19fbb4a2db08d1774"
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
