class Clippy < Formula
  desc "Copy files from your terminal that actually paste into GUI apps"
  homepage "https://github.com/neilberkman/clippy"
  url "https://github.com/neilberkman/clippy/archive/refs/tags/v1.12.3.tar.gz"
  sha256 "cb6f61e7cccd59d5e05d5bec60a49f512c999aa01bfc57902fb4dab74d6857aa"
  license "MIT"

  bottle do
    manifest_sha256 "917afced2b5f8589f791d92f0fb0e24f6546d8d337f410a56b6b3f7a04ff3350"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e5c5d5a38f72558a88e6915f96d5e3eccbf211a50ab662975084fae069a52edf"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1072e639c4e0290694918020f08a59f1fa2c0bcb3a07998b42fc152873e78b1c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c097e2788085098aa01b32508c627d234da4b8810b9745a5819440737f99f82d"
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
