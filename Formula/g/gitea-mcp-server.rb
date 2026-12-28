class GiteaMcpServer < Formula
  desc "Interactive with Gitea instances with MCP"
  homepage "https://gitea.com/gitea/gitea-mcp"
  url "https://gitea.com/gitea/gitea-mcp/archive/v1.14.0.tar.gz"
  sha256 "0199f4463be8d1507b44fe0a0c00e28ee3afd488762cf3a11103fa319e462496"
  license "MIT"
  head "https://gitea.com/gitea/gitea-mcp.git", branch: "main"

  bottle do
    manifest_sha256 "8f335709bc06f7d5518eaffa916f2dd58facbc9aab3c47f599b37b38bb987567"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "afb94f82403c4207fd5e5393683271177421894f17bf969c02b12078c168afa8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "afb94f82403c4207fd5e5393683271177421894f17bf969c02b12078c168afa8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "afb94f82403c4207fd5e5393683271177421894f17bf969c02b12078c168afa8"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0fd45be50186a1cc4a4ef4e3802263e8a89fc7a1f1c414c436c9e90e89b65cf1"
    sha256 cellar: :any,                 x86_64_linux:      "3bd7af52c94e4b14585661db271418468653fab247f34cfadc4b54ab2d12c029"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}")
  end

  test do
    json = <<~JSON
      {"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26"}}
      {"jsonrpc":"2.0","id":2,"method":"tools/list"}
    JSON

    # Read the reply before closing stdin: 1.7.0 exits non-zero on EOF without flushing
    output = IO.popen("#{bin}/gitea-mcp-server stdio", "r+") do |io|
      io.write json
      io.readline
    end
    assert_match "Gitea MCP Server", output
  end
end
