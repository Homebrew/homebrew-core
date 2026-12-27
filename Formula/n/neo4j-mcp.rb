class Neo4jMcp < Formula
  desc "Neo4j official Model Context Protocol server for AI tools"
  homepage "https://neo4j.com/docs/mcp/current/"
  url "https://github.com/neo4j/mcp/archive/refs/tags/v2.2.0.tar.gz"
  sha256 "fdbee836d0df8a474e94ba8f363ee452c09f60f8cc1b6faac081814b96985c25"
  license "GPL-3.0-or-later"
  head "https://github.com/neo4j/mcp.git", branch: "main"

  bottle do
    manifest_sha256 "8d8b64eaf30977bdf2d2f1a743be35c279e69cb921bb46495dfada9a839df54b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "28c0cb3c77dac12326dae438f3bc61f880198e758c70f1c98c97fc7fcd3bce5c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "28c0cb3c77dac12326dae438f3bc61f880198e758c70f1c98c97fc7fcd3bce5c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "28c0cb3c77dac12326dae438f3bc61f880198e758c70f1c98c97fc7fcd3bce5c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "de330f0587ca3671564e9a62cf07cfc12622f87d50d309e3effc2682edc37e51"
    sha256 cellar: :any,                 x86_64_linux:      "8653162ea27edb5a78fd0872886246ba3e30c17026f20d1a715d0596040f7450"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.Version=v#{version}"), "./cmd/neo4j-mcp"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/neo4j-mcp --version")

    json = <<~JSON
      {"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26"}}
      {"jsonrpc":"2.0","id":2,"method":"tools/list"}
    JSON

    output = pipe_output("#{bin}/neo4j-mcp 2>&1", json, 1)
    assert_match "Neo4j URI is required", output
  end
end
