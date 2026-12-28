class AgentManager < Formula
  desc "Run Claude Code, Codex, OpenCode and other AI coding agents in tmux"
  homepage "https://agent-manager.dev/"
  url "https://github.com/YoanWai/agent-manager/archive/refs/tags/v0.51.0.tar.gz"
  sha256 "21acbaedde334e92fa840b26bbd372474a9f2116d894e7fc77d4de578a589bf4"
  license "Apache-2.0"
  head "https://github.com/YoanWai/agent-manager.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "d82d5169ce4f007bc10984becfaa19b4b7af8240e8f32074b954bb702010d344"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1dd81ae6e01df3a46d000b99f474a02b50207b9f69183a2db56e62239486e4a1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4203d973b033e854b6ef7d5b3e073ed4a5b3be32a5025508d0ae1d9c67fca0b5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "06c6fa9ed7a10db154fcbfe92f8d084b648ddec98e73ac28dd99f2949ac0e435"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d2cda91fe33a89040ddd3f6cf12469b9bf9a63f2f264e36cbfbda93bfafe39e5"
    sha256 cellar: :any,                 x86_64_linux:      "08357ff2ea7bd93f41fbd83bd3053ee38e05902a5ba65e6ecd07f04781abdf75"
  end

  depends_on "go" => :build
  depends_on "tmux"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X main.version=#{version}
      -X main.buildSource=Homebrew
    ]
    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/agent-manager --version")

    IO.popen("#{bin}/agent-manager mcp", "r+") do |mcp|
      mcp.puts '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26"}}'
      assert_match "\"name\":\"agent-manager\",\"version\":\"#{version}\"", mcp.gets
      mcp.puts '{"jsonrpc":"2.0","method":"notifications/initialized"}'
      mcp.puts '{"jsonrpc":"2.0","id":2,"method":"tools/list"}'
      assert_match "\"name\":\"create_terminal\"", mcp.gets
    end

    require "expect"
    require "io/console"
    require "pty"
    ENV["TERM"] = "xterm"
    PTY.spawn(bin/"agent-manager") do |r, _w, pid|
      r.winsize = [40, 120]
      refute_nil r.expect("Welcome to agent-manager", 30), "the TUI never rendered its welcome message"
      Process.kill("TERM", pid)
    rescue Errno::EIO
      # GNU/Linux raises EIO when read is done on closed pty
    end
  end
end
