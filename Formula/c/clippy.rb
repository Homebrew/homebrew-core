class Clippy < Formula
  desc "Copy files from your terminal that actually paste into GUI apps"
  homepage "https://github.com/neilberkman/clippy"
  url "https://github.com/neilberkman/clippy/archive/refs/tags/v1.13.0.tar.gz"
  sha256 "eb0df216cfe29a5b23a79b2afb3cfb57a9fb206db18d323802c21dc7e715b237"
  license "MIT"

  bottle do
    manifest_sha256 "c9ce67880aa59479e8123eb88a805dac33eadc5e346c647e57f4e5fa8a47b4a1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "199258011d32567258649f7833043897953f21477b7d139da3f57720ab0f1f7f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "21f604cd710773d202cf27236744bd1ceb69d3b9592fd72cd9a7c8059143f610"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "719310e62e277c11ff64b3154a12ed0e361ac52a26225f3d37581b304b5a56be"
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
