class GithubMcpServer < Formula
  desc "GitHub Model Context Protocol server for AI tools"
  homepage "https://github.com/github/github-mcp-server"
  url "https://github.com/github/github-mcp-server/archive/refs/tags/v2.4.1.tar.gz"
  sha256 "858b7b9dc779e27142691997d455ab252a278cd8e59b24b9c53870144a86117a"
  license "MIT"
  head "https://github.com/github/github-mcp-server.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "733e3c2f5f63fdc1fc4215ad254a1cdf3dd8e725b37eba44309a714aae75dcd2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "997bc6a7ab1e3bb097f46cf32864bf8321afaf6f80bdde9d5fec4f3ecd85b722"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "997bc6a7ab1e3bb097f46cf32864bf8321afaf6f80bdde9d5fec4f3ecd85b722"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "997bc6a7ab1e3bb097f46cf32864bf8321afaf6f80bdde9d5fec4f3ecd85b722"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "aa2263a47ae1bb98677a50e7b18cab67f9e7567125b635d280af412c229cf017"
    sha256 cellar: :any,                 x86_64_linux:      "f580f243ff683cb738a6db4c02c5b492435b11c50241bdd375c14b3e3e239df3"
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
