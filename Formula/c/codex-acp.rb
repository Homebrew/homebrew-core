class CodexAcp < Formula
  desc "ACP server that exposes Codex CLI functionality for ACP-compatible clients"
  homepage "https://github.com/agentclientprotocol/codex-acp"
  url "https://registry.npmjs.org/@agentclientprotocol/codex-acp/-/codex-acp-2.13.0.tgz"
  sha256 "e5a78d89c049708e8d38aa121e4dbdaf30f12e8caa0ab85c65cc31c1adab6d98"
  license "Apache-2.0"
  head "https://github.com/agentclientprotocol/codex-acp.git", branch: "main"

  bottle do
    manifest_sha256 "2ca4dae7dc50470358f6670c69bf696ec9cb903875ed784511c558ea61986055"
    sha256 cellar: :any, arm64_golden_gate: "90c2ec8ebda57221083445c0ceba8cceb890909f67291f904121d2a74d6c48f2"
    sha256 cellar: :any, arm64_tahoe:       "90c2ec8ebda57221083445c0ceba8cceb890909f67291f904121d2a74d6c48f2"
    sha256 cellar: :any, arm64_sequoia:     "90c2ec8ebda57221083445c0ceba8cceb890909f67291f904121d2a74d6c48f2"
    sha256 cellar: :any, arm64_linux:       "feb33b89cc6a7cbd99974abc1f8d6792f5ba1cf73f448eaddd3c3aefe25595b1"
    sha256 cellar: :any, x86_64_linux:      "c88effb514f2b696c8eb34cb66ff61f4903ce4cbb19fc04687a9c37ba04c72fa"
  end

  depends_on "node"

  deny_network_access!

  def fetch
    system "npm", "install", *std_npm_args(prefix: Dir.mktmpdir)
  end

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
