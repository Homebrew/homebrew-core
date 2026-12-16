class McpPublisher < Formula
  desc "Publisher CLI tool for the Official Model Context Protocol (MCP) Registry"
  homepage "https://github.com/modelcontextprotocol/registry"
  url "https://github.com/modelcontextprotocol/registry/archive/refs/tags/v1.8.34.tar.gz"
  sha256 "23a07eeaeb8c400bcdeacbd1db3bcdeb827ada8e1e42adb348120f89cb695ddd"
  license "MIT"
  head "https://github.com/modelcontextprotocol/registry.git", branch: "main"

  bottle do
    manifest_sha256 "416622997554b70ea5c40df01843d55ae5e8c3b500c8f04adbbebdf3282c782f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f3b60b52ea674ac4bc8c3baaef56d6877c5c0f77c01ff8759cc1af499fe95c06"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f3b60b52ea674ac4bc8c3baaef56d6877c5c0f77c01ff8759cc1af499fe95c06"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f3b60b52ea674ac4bc8c3baaef56d6877c5c0f77c01ff8759cc1af499fe95c06"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7e4522846798b28fd399ddcb4d6ec64086cc4c53208b05693f05f907dfb21754"
    sha256 cellar: :any,                 x86_64_linux:      "2761621698345410f352620224d7d7654f3a8a8fbf6515b4818595570a2151dc"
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
