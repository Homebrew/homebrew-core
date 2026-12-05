class Clippy < Formula
  desc "Copy files from your terminal that actually paste into GUI apps"
  homepage "https://github.com/neilberkman/clippy"
  url "https://github.com/neilberkman/clippy/archive/refs/tags/v1.10.1.tar.gz"
  sha256 "5f26f38a62a358aa12ea48937e1fa490e7ea11b10e08fdb4f3d9262fd30b08c1"
  license "MIT"

  bottle do
    manifest_sha256 "13cbae76d1a7f12108ed6324addfe42272372276fabfea280e2461196c31fe3c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "558790bfac2fcb06eec68a9c40a78c5f46baf88b33c932d127395304e3abef1b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "41dbce57d68b3d0ff92712bece4d6144a50799d00da64c0e9e39b9925c89d323"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a309d0114fd40534720f5697b0c115940f99cff7b1213c488c4c846b1698caef"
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
