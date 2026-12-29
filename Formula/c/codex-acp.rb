class CodexAcp < Formula
  desc "ACP server that exposes Codex CLI functionality for ACP-compatible clients"
  homepage "https://github.com/agentclientprotocol/codex-acp"
  url "https://registry.npmjs.org/@agentclientprotocol/codex-acp/-/codex-acp-2.18.0.tgz"
  sha256 "f48fb195c509ddff3e9f881470bb96398f9decf449a87cb02f92567110aceb13"
  license "Apache-2.0"
  head "https://github.com/agentclientprotocol/codex-acp.git", branch: "main"

  bottle do
    manifest_sha256 "498a19b56aa15213997aeab3c14f97945cbc259bc468d9cd427615dda42d6448"
    sha256 cellar: :any, arm64_golden_gate: "0c66a6c147bc55ac67e0195017adc981604b3d8ddfdc52627c0d4c7a612897bc"
    sha256 cellar: :any, arm64_tahoe:       "0c66a6c147bc55ac67e0195017adc981604b3d8ddfdc52627c0d4c7a612897bc"
    sha256 cellar: :any, arm64_sequoia:     "0c66a6c147bc55ac67e0195017adc981604b3d8ddfdc52627c0d4c7a612897bc"
    sha256 cellar: :any, arm64_linux:       "82337418d1e8a5c5f73bacd9301720e339b77c1729c75da7d536ee2dae47da14"
    sha256 cellar: :any, x86_64_linux:      "645499eb0fdf2228ffde188305af1e31f4d8be770241e27841ce682517575159"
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
