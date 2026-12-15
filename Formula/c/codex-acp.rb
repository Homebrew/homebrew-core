class CodexAcp < Formula
  desc "ACP server that exposes Codex CLI functionality for ACP-compatible clients"
  homepage "https://github.com/agentclientprotocol/codex-acp"
  url "https://registry.npmjs.org/@agentclientprotocol/codex-acp/-/codex-acp-2.15.0.tgz"
  sha256 "308b00d53f193091c1faf16d85e67e8234bde118ccd30140ecc01af33d79a70d"
  license "Apache-2.0"
  head "https://github.com/agentclientprotocol/codex-acp.git", branch: "main"

  bottle do
    manifest_sha256 "b01df70cf047866473db75d93e934863ffcc4fbc844d59492497972830b41878"
    sha256 cellar: :any, arm64_golden_gate: "b412010882a85fe69fac68e11035d05ed754d9995eb744d24a216642d7af1985"
    sha256 cellar: :any, arm64_tahoe:       "b412010882a85fe69fac68e11035d05ed754d9995eb744d24a216642d7af1985"
    sha256 cellar: :any, arm64_sequoia:     "b412010882a85fe69fac68e11035d05ed754d9995eb744d24a216642d7af1985"
    sha256 cellar: :any, arm64_linux:       "db6363b6571a63e0a3b556afd7ab34e9d5519f9bce6eac5b2a52c5ef297bc763"
    sha256 cellar: :any, x86_64_linux:      "138c17870c73d85c154a3966fc53895987c93c069461f9d39002b08866a2ada4"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
    rm libexec.glob("lib/node_modules/**/codex-resources/zsh/bin/zsh") if OS.linux?
  end

  test do
    json = <<~JSON
      {"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":1}}
    JSON

    Open3.popen3(bin/"codex-acp") do |stdin, stdout, _e, w|
      stdin.write json
      sleep 3
      output = stdout.readline
      assert_match("\"protocolVersion\":1", output)
      assert_match("\"agentInfo\":{\"name\":\"@agentclientprotocol/codex-acp\"", output)
      Process.kill("KILL", w.pid)
    end
  end
end
