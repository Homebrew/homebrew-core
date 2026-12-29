class McpPublisher < Formula
  desc "Publisher CLI tool for the Official Model Context Protocol (MCP) Registry"
  homepage "https://github.com/modelcontextprotocol/registry"
  url "https://github.com/modelcontextprotocol/registry/archive/refs/tags/v1.8.55.tar.gz"
  sha256 "f8326beb092b8633f280be26ebc5abc6b880ef4e7a54f0667ae8d43c8c964240"
  license "MIT"
  head "https://github.com/modelcontextprotocol/registry.git", branch: "main"

  bottle do
    manifest_sha256 "6c54b3bc3b7fe3797f55d21d9c520e4312bb7d5c60911dba31fe35522c70be0a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f89739677ea1005de9bfc24524985e7128f325e7fc2cd37e63e3f1278b3b8511"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f89739677ea1005de9bfc24524985e7128f325e7fc2cd37e63e3f1278b3b8511"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f89739677ea1005de9bfc24524985e7128f325e7fc2cd37e63e3f1278b3b8511"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c1aca7dcee5b21612b3dcef505586f7815cb35751ebe46fad549d8c0df274a58"
    sha256 cellar: :any,                 x86_64_linux:      "a5f94302755fcba573d69d84ca52aa78181c93637b891bc4d61b4424731d0ab4"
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
