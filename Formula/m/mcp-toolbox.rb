class McpToolbox < Formula
  desc "MCP server for databases"
  homepage "https://github.com/googleapis/mcp-toolbox"
  url "https://github.com/googleapis/mcp-toolbox/archive/refs/tags/v1.21.0.tar.gz"
  sha256 "cf3e082ad924475905f05b9a84a33724d3cb7a3cc2f23dc224452584a696a18d"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "498a53d0e8e68b1cb263755160b0811a603636c002a0829ab0b0c9c51cc35098"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8e1752ee1b21edfd94b2a1a16e735f4ae41fab187f2578e908bbe4885d11dd5a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a12456dc85ce6de04260f93e268620566cf0bcdef15c9c36a1f418df3a36ae76"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "685c858850a74f14e47713007c5e16b372ea3e425b43fb9471acdfe4d31dc7f3"
    sha256 cellar: :any,                 arm64_linux:       "91f20a37a4727eb40fb9ebcf440feb49b29f536e4473da583a209c910c197d9f"
    sha256 cellar: :any,                 x86_64_linux:      "ec9ff349c293b8a7f41b324c1ad6eb9e56e64e92bb6166e2167f31d8c799d5ab"
  end

  depends_on "go" => :build

  conflicts_with "kahip", because: "both install `toolbox` binaries"

  # `test do` block binds a local port
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?

    ldflags = %W[-X github.com/googleapis/genai-toolbox/cmd.buildType=#{tap.user}]
    system "go", "build", *std_go_args(ldflags:, output: bin/"toolbox")
    generate_completions_from_executable(bin/"toolbox", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/toolbox --version")

    (testpath/"tools.yaml").write <<~YAML
      sources:
        my-sqlite-memory-db:
          kind: "sqlite"
          database: ":memory:"
    YAML

    port = free_port
    with_test_process(bin/"toolbox", "--tools-file", testpath/"tools.yaml", "--port", port.to_s) do
      sleep 5
      output = shell_output("curl -s -i http://localhost:#{port} 2>&1")
      assert_match "HTTP/1.1 200 OK", output, "Expected HTTP/1.1 200 OK response"
    end
  end
end
