class McpToolbox < Formula
  desc "MCP server for databases"
  homepage "https://github.com/googleapis/mcp-toolbox"
  url "https://github.com/googleapis/mcp-toolbox/archive/refs/tags/v1.19.0.tar.gz"
  sha256 "66fd699eac876ba132682fc33f694a36d3d2f08b474d80b36b2230aa30ce2162"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "809ec2988422c26532317dd7bb5c62e646408fe7c41890371822206adc827851"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a957cc89622faaa857ac686d88dda7b4bd3a60757f3fd5f45ef8073839b702fe"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "033a371ce1cddd222b45ea403cf5b4fdb7166563f26aecf79bf84915e943678a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4b2fa29085ea7a3ecb40428e25debc6cf29146eb485d431236e6d9187ea748f9"
    sha256 cellar: :any,                 arm64_linux:       "14b6239a7254be435972a07f6fa9d8593bcaa85c0bc94ce4d14fbd214ab63d25"
    sha256 cellar: :any,                 x86_64_linux:      "500eb2e349e2914545c234b949f2175bc967ce31a294e11c78be043ea8492356"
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
