class CodexAcp < Formula
  desc "ACP server that exposes Codex CLI functionality for ACP-compatible clients"
  homepage "https://github.com/agentclientprotocol/codex-acp"
  url "https://registry.npmjs.org/@agentclientprotocol/codex-acp/-/codex-acp-2.16.1.tgz"
  sha256 "47decb2b1871bac53a3605c386e38a056850c010656f56a19e7668ee87f0eb81"
  license "Apache-2.0"
  head "https://github.com/agentclientprotocol/codex-acp.git", branch: "main"

  bottle do
    manifest_sha256 "f12812c1aa9de8ea5e976e6ac176ce9f1336870e14253942a9b2eeda79744065"
    sha256 cellar: :any, arm64_golden_gate: "9c30d516cb74b1c0ebd86be75dd6e3593ba133e190cd4c0e32d1ecd3cd13fa28"
    sha256 cellar: :any, arm64_tahoe:       "9c30d516cb74b1c0ebd86be75dd6e3593ba133e190cd4c0e32d1ecd3cd13fa28"
    sha256 cellar: :any, arm64_sequoia:     "9c30d516cb74b1c0ebd86be75dd6e3593ba133e190cd4c0e32d1ecd3cd13fa28"
    sha256 cellar: :any, arm64_linux:       "af3bb459082ea81e492cd49586f5472630377e4dbfa69963c83a8f3ac84a28a8"
    sha256 cellar: :any, x86_64_linux:      "81a3d8979b1e516791c09b51ff23bde185eba34a0ad89d8254dd5997f9353eaa"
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
