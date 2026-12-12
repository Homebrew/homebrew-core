class CodexAcp < Formula
  desc "ACP server that exposes Codex CLI functionality for ACP-compatible clients"
  homepage "https://github.com/agentclientprotocol/codex-acp"
  url "https://registry.npmjs.org/@agentclientprotocol/codex-acp/-/codex-acp-2.14.0.tgz"
  sha256 "084f57925a35c7207b1ee1054030066e2ddaaad24ae5ff146ba460d70f8e6dd8"
  license "Apache-2.0"
  head "https://github.com/agentclientprotocol/codex-acp.git", branch: "main"

  bottle do
    manifest_sha256 "f53db17ce61466830cee4b8cfc68943b16fde3201c6ceb261fc4f74399637ee5"
    sha256 cellar: :any, arm64_golden_gate: "c7ac1ed312d7670d0fc359ebd50cdded04d20e877ba43578e8453f5d37ab9de6"
    sha256 cellar: :any, arm64_tahoe:       "c7ac1ed312d7670d0fc359ebd50cdded04d20e877ba43578e8453f5d37ab9de6"
    sha256 cellar: :any, arm64_sequoia:     "c7ac1ed312d7670d0fc359ebd50cdded04d20e877ba43578e8453f5d37ab9de6"
    sha256 cellar: :any, arm64_linux:       "58f5fc7320ad46fe0cfc4dc42adf27505aa4855d89fe128ad8882905d44387a3"
    sha256 cellar: :any, x86_64_linux:      "888d5ed8b2c9dacfaa168a5745035e064fc032f5f7a804ba25dcaa33e0b3da41"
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
