class CodexAcp < Formula
  desc "ACP server that exposes Codex CLI functionality for ACP-compatible clients"
  homepage "https://github.com/agentclientprotocol/codex-acp"
  url "https://registry.npmjs.org/@agentclientprotocol/codex-acp/-/codex-acp-2.14.1.tgz"
  sha256 "405dabd67d753b37ebff047ec634ba8df9e603d2549351498d0557d32a42be1e"
  license "Apache-2.0"
  head "https://github.com/agentclientprotocol/codex-acp.git", branch: "main"

  bottle do
    manifest_sha256 "91717a81e771b8d5d29215d547db8b22b906672db69bb9329e035d186d6bcd72"
    sha256 cellar: :any, arm64_golden_gate: "778547366388ab0b03c1b86352c5d73377d258696aeb6f55092848e9c7048eb3"
    sha256 cellar: :any, arm64_tahoe:       "778547366388ab0b03c1b86352c5d73377d258696aeb6f55092848e9c7048eb3"
    sha256 cellar: :any, arm64_sequoia:     "778547366388ab0b03c1b86352c5d73377d258696aeb6f55092848e9c7048eb3"
    sha256 cellar: :any, arm64_linux:       "601dc5b1ff6105428e7837d63a1903ccfe8ef8da9d6da6e09ce63b9c2e9c310d"
    sha256 cellar: :any, x86_64_linux:      "5944fdde7cfe205836ead87379f4303af6ccdb7f2ffa0469226fd9bd9c7c638f"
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
