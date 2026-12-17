class CodexAcp < Formula
  desc "ACP server that exposes Codex CLI functionality for ACP-compatible clients"
  homepage "https://github.com/agentclientprotocol/codex-acp"
  url "https://registry.npmjs.org/@agentclientprotocol/codex-acp/-/codex-acp-2.16.1.tgz"
  sha256 "47decb2b1871bac53a3605c386e38a056850c010656f56a19e7668ee87f0eb81"
  license "Apache-2.0"
  head "https://github.com/agentclientprotocol/codex-acp.git", branch: "main"

  bottle do
    manifest_sha256 "622a97cb1c9e3833065be2dee28af05e80e60fcf9c7dbfaabd65424fb1520fff"
    sha256 cellar: :any, arm64_golden_gate: "995028300a067b033df03074c95596970e753ad56f17f14712edf38e3e3e0053"
    sha256 cellar: :any, arm64_tahoe:       "995028300a067b033df03074c95596970e753ad56f17f14712edf38e3e3e0053"
    sha256 cellar: :any, arm64_sequoia:     "995028300a067b033df03074c95596970e753ad56f17f14712edf38e3e3e0053"
    sha256 cellar: :any, arm64_linux:       "d407c09f62a1c679ac230333e5d5b49b02e2c285dbc66bc57fffa703e6f7574f"
    sha256 cellar: :any, x86_64_linux:      "41a9c08eee2d257d42b638ce2b6e1f49f28d503c51b1d936caf6977eccb1479f"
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
