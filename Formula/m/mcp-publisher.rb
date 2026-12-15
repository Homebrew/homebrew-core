class McpPublisher < Formula
  desc "Publisher CLI tool for the Official Model Context Protocol (MCP) Registry"
  homepage "https://github.com/modelcontextprotocol/registry"
  url "https://github.com/modelcontextprotocol/registry/archive/refs/tags/v1.8.33.tar.gz"
  sha256 "04dfb2357e35acd7bbb9fdc5759f6d8ea7dd35be57c7006e4ee35c17f0fe3e2c"
  license "MIT"
  head "https://github.com/modelcontextprotocol/registry.git", branch: "main"

  bottle do
    manifest_sha256 "0f754eeeaaeb8cb68e0633d181e7259610d67a880adaede7f54db56854a34c47"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f96d8e3dab9ae80a2e7929594eb06f69547f12d1996dbd0ce04c42d8df0458f8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f96d8e3dab9ae80a2e7929594eb06f69547f12d1996dbd0ce04c42d8df0458f8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f96d8e3dab9ae80a2e7929594eb06f69547f12d1996dbd0ce04c42d8df0458f8"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d965bfbba9f066332bc19f3d9e32a193f7538a2c148f5b51b2582b09b4f4578e"
    sha256 cellar: :any,                 x86_64_linux:      "b989f2e958c47931ed203987b31b2d9a931f3f9b0c791d18c2b679c6b08b3317"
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
