class CodexAcp < Formula
  desc "ACP server that exposes Codex CLI functionality for ACP-compatible clients"
  homepage "https://github.com/agentclientprotocol/codex-acp"
  url "https://registry.npmjs.org/@agentclientprotocol/codex-acp/-/codex-acp-2.17.0.tgz"
  sha256 "5a9d27215ff2f001ff88cb0c09fe1c6cf8a783d42dca21d1cdebb1ab030ed092"
  license "Apache-2.0"
  head "https://github.com/agentclientprotocol/codex-acp.git", branch: "main"

  bottle do
    manifest_sha256 "7d1cfaa53541b1e62eb87af877829e1c44688908483ef7a73ed06bd5da079c0d"
    sha256 cellar: :any, arm64_golden_gate: "dd082a885e6153c5a6dbfaa33585b8e833c28e8f55b78b2facec3d86c7d5ffd9"
    sha256 cellar: :any, arm64_tahoe:       "dd082a885e6153c5a6dbfaa33585b8e833c28e8f55b78b2facec3d86c7d5ffd9"
    sha256 cellar: :any, arm64_sequoia:     "dd082a885e6153c5a6dbfaa33585b8e833c28e8f55b78b2facec3d86c7d5ffd9"
    sha256 cellar: :any, arm64_linux:       "5c06e4e03d3304d4ccf9ad4947bb956885382fcaa7b8cd29b882c8a4bf194317"
    sha256 cellar: :any, x86_64_linux:      "3b5dbdad598e3eda783f861bf174df9d28d7c81a400c0c0ba56efbc2e8cccb5f"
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
