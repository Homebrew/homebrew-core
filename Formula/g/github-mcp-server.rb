class GithubMcpServer < Formula
  desc "GitHub Model Context Protocol server for AI tools"
  homepage "https://github.com/github/github-mcp-server"
  url "https://github.com/github/github-mcp-server/archive/refs/tags/v2.4.2.tar.gz"
  sha256 "8290d3fd7979024726480730edc2fc753e08fd398645307c54ddd427b0c84885"
  license "MIT"
  head "https://github.com/github/github-mcp-server.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "23b2a4bd58e6003d3c78ba5b184228cbfb4f7af764e8de98dd183ad9fba5216f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b59c7ae250715260d44a9513e30cdcea35f2b95a417f5c78ff2be6f9d872c7a1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b59c7ae250715260d44a9513e30cdcea35f2b95a417f5c78ff2be6f9d872c7a1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b59c7ae250715260d44a9513e30cdcea35f2b95a417f5c78ff2be6f9d872c7a1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "47ca8e0da1a0ce6d228fc07f183feec56b2a890cf3bb854be590622a2a7de69b"
    sha256 cellar: :any,                 x86_64_linux:      "8db1eb3eb72d740ba226d8709b7c5f545130912a49e8f54df6ea424d71ad00bb"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: :goreleaser), "./cmd/github-mcp-server"

    generate_completions_from_executable(bin/"github-mcp-server", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/github-mcp-server --version")

    ENV["GITHUB_PERSONAL_ACCESS_TOKEN"] = "test"

    json = <<~JSON
      {"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"homebrew","version":"#{version}"}}}
      {"jsonrpc":"2.0","method":"notifications/initialized","params":{}}
    JSON

    out = pipe_output("#{bin}/github-mcp-server stdio 2>&1", json)
    assert_includes out, "GitHub MCP Server running on stdio"
  end
end
