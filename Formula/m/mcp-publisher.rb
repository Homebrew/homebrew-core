class McpPublisher < Formula
  desc "Publisher CLI tool for the Official Model Context Protocol (MCP) Registry"
  homepage "https://github.com/modelcontextprotocol/registry"
  url "https://github.com/modelcontextprotocol/registry/archive/refs/tags/v1.8.69.tar.gz"
  sha256 "5813bc7b77e38b9fb2e98e205f03fdb6eebee24396f37256c8c346a069b83015"
  license "MIT"
  head "https://github.com/modelcontextprotocol/registry.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "7c3e0e962b0b1b91bde278b638f0728cd16fe5f2bfd189749a351a454f0f29b9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fd350b953163bdb409192a1b0c338151bdf6baca70c8046c48bc94605669e937"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fd350b953163bdb409192a1b0c338151bdf6baca70c8046c48bc94605669e937"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fd350b953163bdb409192a1b0c338151bdf6baca70c8046c48bc94605669e937"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7293787c2a40d72b361fa9b1a7b7ef2f3029e4fe849eb2a3d5e26f23ff5c2fdf"
    sha256 cellar: :any,                 x86_64_linux:      "bb442bb4fc3e46da869fa2c2f9ccfcd2d61e7b3bff1bb4cd57ad53625330fba4"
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
