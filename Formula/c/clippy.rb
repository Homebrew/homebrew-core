class Clippy < Formula
  desc "Copy files from your terminal that actually paste into GUI apps"
  homepage "https://github.com/neilberkman/clippy"
  url "https://github.com/neilberkman/clippy/archive/refs/tags/v1.12.2.tar.gz"
  sha256 "1cad2ab4e1a7a1255642b2fbde6a7c60304a0c77789083e93aa7e03a74e99ac9"
  license "MIT"

  bottle do
    manifest_sha256 "31c634dcedb89da39c8e2b33180e87ec1a146e8fc4f40284e09e9b56a7b5457c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "76499d2cc5de0b61aa4e7aaf9a33d12236fcef4a07ea87d38f698bcfebb0ae5d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4bd57269deaa3bddd78831c7c9b8dcba251c332e163042c0097e9dc9c43c0207"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "77845bffe5544d3ce4a19f044a71a7a10dfb382ddf4e537fe11cac46d5eabb57"
  end

  depends_on "go" => :build
  depends_on :macos

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/neilberkman/clippy/cmd/internal/common.Version=#{version}
      -X github.com/neilberkman/clippy/cmd/internal/common.Commit=#{tap.user}
      -X github.com/neilberkman/clippy/cmd/internal/common.Date=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/clippy"
    system "go", "build", *std_go_args(ldflags:, output: bin/"pasty"), "./cmd/pasty"

    %w[clippy pasty].each do |cmd|
      generate_completions_from_executable(bin/cmd, shell_parameter_format: :cobra)
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/clippy --version")
    assert_match version.to_s, shell_output("#{bin}/pasty --version")

    # Writing to the pasteboard needs a GUI session, so exercise the MCP server's file buffer instead
    (testpath/"test.txt").write("test content\n")
    json = <<~JSON
      {"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26"}}
      {"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"buffer_copy","arguments":{"file":"#{testpath}/test.txt"}}}
    JSON
    assert_match "Copied 2 lines from test.txt", pipe_output("#{bin}/clippy mcp-server 2>&1", json, 0)
  end
end
