class Kanzo < Formula
  desc "Self-hosted kanban board and MCP server for coding agents"
  homepage "https://github.com/emanuele-em/kanzo"
  url "https://github.com/emanuele-em/kanzo/archive/refs/tags/v0.4.3.tar.gz"
  sha256 "068c6fb2acfe1a5ed636e973250a3a40afe119867434ddd3a273fe9fd236cd9f"
  license "AGPL-3.0-only"
  head "https://github.com/emanuele-em/kanzo.git", branch: "main"

  bottle do
    manifest_sha256 "3ca40df71f65e503d228bfc9db85e7317c225448261c0e2fdfded151c6795dc9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e6be7b3bbf11b6cc636dc8b43c80b7d4d86f229010f4a3f41782f717f8aaf2c6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a85dfac5ea51e9590df077b50acf4f7fa1d113644c7206311f52b21229fea60e"
    sha256 cellar: :any,                 arm64_sequoia:     "2f53e48682211f550bec5763de6229fd295df022de9a4368951370815842bfc2"
    sha256 cellar: :any,                 arm64_linux:       "fba227a891a6c4307419dfd030632bfbdc32b1e3b91f6b6bf173851e813b8a79"
    sha256 cellar: :any,                 x86_64_linux:      "26da9ac088e53452b4964fd9ecfa187a478e8d3765a1223abdb8c7df43a03f12"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  uses_from_macos "sqlite", since: :tahoe # needs SQLite 3.44 for group_concat(... ORDER BY ...)

  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["LIBSQLITE3_SYS_USE_PKG_CONFIG"] = "1"
    system "cargo", "install", *std_cargo_args
  end

  service do
    run [opt_bin/"kanzo", "--no-open"]
    keep_alive successful_exit: false
    log_path var/"log/kanzo.log"
    error_log_path var/"log/kanzo.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/kanzo --version")

    # An agent makes a project and a task over MCP, and the board serves them.
    ENV["KANZO_HOME"] = (testpath/"kanzo").to_s
    mcp = lambda do |name, arguments|
      session = [
        { jsonrpc: "2.0", id: 1, method: "initialize",
          params: { protocolVersion: "2025-06-18", capabilities: {}, clientInfo: { name: "brew", version: "1" } } },
        { jsonrpc: "2.0", method: "notifications/initialized" },
        { jsonrpc: "2.0", id: 2, method: "tools/call", params: { name:, arguments: } },
      ]
      pipe_output("#{bin}/kanzo mcp", session.map { |message| "#{message.to_json}\n" }.join, 0)
    end
    assert_match "Created project brew", mcp.call("create_project", { slug: "brew", name: "Brew" })
    assert_match "Created brew#1", mcp.call("create_task", { project: "brew", title: "Pour a test" })

    port = free_port
    with_test_process(bin/"kanzo", "--port", port.to_s, "--no-open") do
      output = shell_output("curl --silent --retry 5 --retry-connrefused http://127.0.0.1:#{port}/api/search?q=Pour")
      assert_match "Pour a test", output
    end
  end
end
