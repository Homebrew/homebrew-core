class McpPublisher < Formula
  desc "Publisher CLI tool for the Official Model Context Protocol (MCP) Registry"
  homepage "https://github.com/modelcontextprotocol/registry"
  url "https://github.com/modelcontextprotocol/registry/archive/refs/tags/v1.8.40.tar.gz"
  sha256 "7b277f617c3096f0c604e52441d4d65a3eb34daf124966f26f824bda876c6139"
  license "MIT"
  head "https://github.com/modelcontextprotocol/registry.git", branch: "main"

  bottle do
    manifest_sha256 "02ba999f7bba417a81437d353e14dc861747fefe44c66fc27f3f410424ddca47"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "163bef5e3f14bacc3045b3c9b3df26293557f0c13c7c5410a2011b84fe53da19"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "163bef5e3f14bacc3045b3c9b3df26293557f0c13c7c5410a2011b84fe53da19"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "163bef5e3f14bacc3045b3c9b3df26293557f0c13c7c5410a2011b84fe53da19"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "61975706120f65030116b5bdf6a0876a415494432275532fe2f798ffcc2cd4c1"
    sha256 cellar: :any,                 x86_64_linux:      "b2066ada7dd26ff08a9b1207be6895b01a3bda995847d625242dd8e0e91c5020"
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
