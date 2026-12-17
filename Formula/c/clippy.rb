class Clippy < Formula
  desc "Copy files from your terminal that actually paste into GUI apps"
  homepage "https://github.com/neilberkman/clippy"
  url "https://github.com/neilberkman/clippy/archive/refs/tags/v1.11.0.tar.gz"
  sha256 "c647d1d7742ac634605976b95f8446febea22a13cf05508811574cc0262d10a1"
  license "MIT"

  bottle do
    manifest_sha256 "e45a1e2bc0520f0f48f5426606e91d875a05a206fdc98da4e7775515b97679d6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "55d577887cffb1857dddd6399f4a17cd0713d0adeb42e0cfcb70832c602adcf6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e27e3baeb0fc3b1e2b221789983feda9f95d0a1b3102863a80b665ed381f3b36"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "734ac21f48d8870dfaedfc8a8a24efc41ec12fc1d38c8c59ed862931259cc958"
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
