class Kanzo < Formula
  desc "Self-hosted kanban board and MCP server for coding agents"
  homepage "https://github.com/emanuele-em/kanzo"
  url "https://github.com/emanuele-em/kanzo/archive/refs/tags/v0.4.3.tar.gz"
  sha256 "068c6fb2acfe1a5ed636e973250a3a40afe119867434ddd3a273fe9fd236cd9f"
  license "AGPL-3.0-only"
  head "https://github.com/emanuele-em/kanzo.git", branch: "main"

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
