class Mcpsnoop < Formula
  desc "Transparent proxy and TUI for debugging MCP traffic"
  homepage "https://github.com/kerlenton/mcpsnoop"
  url "https://github.com/kerlenton/mcpsnoop/archive/refs/tags/v0.32.1.tar.gz"
  sha256 "3efe07f90b8d336bae08d713948806366fee04b1523f6f6b42bec4de81e455d9"
  license "MIT"
  head "https://github.com/kerlenton/mcpsnoop.git", branch: "main"

  bottle do
    manifest_sha256 "284a0ac3c8a130c9dff5e847396406b557bc43f21652de1839502fb8518203dd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "93067a9f954c2016cf1ed11f152ae045f778e3d6aa4005b913317ecbe70b267e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "93067a9f954c2016cf1ed11f152ae045f778e3d6aa4005b913317ecbe70b267e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "93067a9f954c2016cf1ed11f152ae045f778e3d6aa4005b913317ecbe70b267e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "fa8ea9a6af0be8c08a1f995d8ca0d9203738760acf84efbe59a3e5dd85551271"
    sha256 cellar: :any,                 x86_64_linux:      "4b44aac9a642e2063a786bdde0e11340a3604de14732a3d20a3b78d39609066a"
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
