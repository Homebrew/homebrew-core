class McpPublisher < Formula
  desc "Publisher CLI tool for the Official Model Context Protocol (MCP) Registry"
  homepage "https://github.com/modelcontextprotocol/registry"
  url "https://github.com/modelcontextprotocol/registry/archive/refs/tags/v1.8.35.tar.gz"
  sha256 "20682854a99370bbaa48922dabb3f7266f5257e5f37c355745f968c9f35f2374"
  license "MIT"
  head "https://github.com/modelcontextprotocol/registry.git", branch: "main"

  bottle do
    manifest_sha256 "3ffc3083130f7a772d76af995da855c6ec4704a87a66a288b5f84a4bc2f75347"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "abaec21095b0958ad8ce621001b7b8b9d86d0bbf1fda789ab42ef950eb40773a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "abaec21095b0958ad8ce621001b7b8b9d86d0bbf1fda789ab42ef950eb40773a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "abaec21095b0958ad8ce621001b7b8b9d86d0bbf1fda789ab42ef950eb40773a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "904b5af6869514aecdee243f48a0eb27bace57058b0517d6a22825098cb4165e"
    sha256 cellar: :any,                 x86_64_linux:      "0a1d9b7fe9dda8cff5dad9891e6253e16160606ed1f472dfa333f193f9673b38"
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
