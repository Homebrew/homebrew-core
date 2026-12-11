class McpToolbox < Formula
  desc "MCP server for databases"
  homepage "https://github.com/googleapis/mcp-toolbox"
  url "https://github.com/googleapis/mcp-toolbox/archive/refs/tags/v1.20.0.tar.gz"
  sha256 "20629bf5d9c5a820aea4296e2310118fceaccf2f1beed5642a6b7860a4153c98"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "c97e35292036ee60bc1b5341189d09ed0670643f0c65796ab13fc226fbbde938"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3e2bdebf97b99e2ee5b75bc4b341089907d816695c949ab974fbc20e85db0e46"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c86def3848ca5e1d1f209abf901905e72bc2c9870f22fc0822bac8e22b871e37"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cb8bd1d4646afae576defe7b71d45e87b5a9dc2211a1aee8aff1bfaca2400bb0"
    sha256 cellar: :any,                 arm64_linux:       "3d55dbe8a55e11733a25a6f4830e629f348c78b1979ca4d3afb930671d69b4e7"
    sha256 cellar: :any,                 x86_64_linux:      "1674970e5d5a85320cc7cde906db5441f58c6f45e4774a7e149ccbb2cc765072"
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
