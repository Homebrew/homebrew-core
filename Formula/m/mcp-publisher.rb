class McpPublisher < Formula
  desc "Publisher CLI tool for the Official Model Context Protocol (MCP) Registry"
  homepage "https://github.com/modelcontextprotocol/registry"
  url "https://github.com/modelcontextprotocol/registry/archive/refs/tags/v1.8.26.tar.gz"
  sha256 "c49a1a277aa902758c50cb55d178b59118fc505eae95c69b73aad3bbaf53a946"
  license "MIT"
  head "https://github.com/modelcontextprotocol/registry.git", branch: "main"

  bottle do
    manifest_sha256 "ae0c9f6b65f51741329bd367fb4b625e1c7b561c5d5437469c0ed5f22bc0effd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ba7217d746724b15c6b09d7f66aa73e378a1fb7a0736fe267705fa9bf2514a8f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ba7217d746724b15c6b09d7f66aa73e378a1fb7a0736fe267705fa9bf2514a8f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ba7217d746724b15c6b09d7f66aa73e378a1fb7a0736fe267705fa9bf2514a8f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3f050e53104dc506e5d41fb74e657ea735d0ee8ccd3c42d58bb71051e44a5a1d"
    sha256 cellar: :any,                 x86_64_linux:      "e1951b714b00f70a9ab2f4fc77cec1d51aceaefe1f705160c6ad1aac667a32b3"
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
