class McpPublisher < Formula
  desc "Publisher CLI tool for the Official Model Context Protocol (MCP) Registry"
  homepage "https://github.com/modelcontextprotocol/registry"
  url "https://github.com/modelcontextprotocol/registry/archive/refs/tags/v1.8.38.tar.gz"
  sha256 "1c063bc5b7fc73a3259795fd83875587c4671ec8abe922b2fd00abbfe7fe927c"
  license "MIT"
  head "https://github.com/modelcontextprotocol/registry.git", branch: "main"

  bottle do
    manifest_sha256 "ad011fce5670da651d520f3a424082e9740132c55a5e05bb9f618d639a316ec7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d36c55aa0ef47ac8e49dde70d3d478c65b895c72254ce6f08d946c4078f4fea0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d36c55aa0ef47ac8e49dde70d3d478c65b895c72254ce6f08d946c4078f4fea0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d36c55aa0ef47ac8e49dde70d3d478c65b895c72254ce6f08d946c4078f4fea0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "dc4393325f43a36ada103e00c3f18e38c8119d41d04b1595c7f4765f3521aecd"
    sha256 cellar: :any,                 x86_64_linux:      "376434cacb0e3af2e13cfd07472543bee0b6e3ed53ca44d6fdf08b3d64f951bb"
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
