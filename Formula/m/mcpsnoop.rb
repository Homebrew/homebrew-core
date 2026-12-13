class Mcpsnoop < Formula
  desc "Transparent proxy and TUI for debugging MCP traffic"
  homepage "https://github.com/kerlenton/mcpsnoop"
  url "https://github.com/kerlenton/mcpsnoop/archive/refs/tags/v0.30.0.tar.gz"
  sha256 "c75ba645ccfe4714e46820e48ed740689a00e346e9d2558dc2409e297d175e25"
  license "MIT"
  head "https://github.com/kerlenton/mcpsnoop.git", branch: "main"

  bottle do
    manifest_sha256 "76bf00d3b185fade00668b1e851732ed85c491cec605060f334d99ad187a1fe3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1cd1e2c7bc3f0cbcc6519bf5edc8e6c86f643a14bbc86946b13aa783ac88d5a9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1cd1e2c7bc3f0cbcc6519bf5edc8e6c86f643a14bbc86946b13aa783ac88d5a9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1cd1e2c7bc3f0cbcc6519bf5edc8e6c86f643a14bbc86946b13aa783ac88d5a9"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7cb312a31bd848260f5e9f34d9ff59cb40289c63d0e2cefe4f20a61ae1a99ee9"
    sha256 cellar: :any,                 x86_64_linux:      "e7f593099abff790b38865508561f27710dfd8964920a8a120acf785dc7a5c3f"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}"), "./cmd/mcpsnoop"
    generate_completions_from_executable(bin/"mcpsnoop", "completion")
  end

  test do
    ENV["MCPSNOOP_HOME"] = testpath
    assert_match version.to_s, shell_output("#{bin}/mcpsnoop version")

    # Wrap a trivial "server" so the shim writes a real session, then check it.
    system bin/"mcpsnoop", "--label", "brewtest", "--", "true"
    assert_match "brewtest", shell_output("#{bin}/mcpsnoop export -T text")
  end
end
