class Cliproxyapi < Formula
  desc "Wrap Gemini CLI, Codex, Claude Code, Qwen Code as an API service"
  homepage "https://github.com/router-for-me/CLIProxyAPI"
  url "https://github.com/router-for-me/CLIProxyAPI/archive/refs/tags/v8.1.23.tar.gz"
  sha256 "6cbb0d5fdf3a3c7529dfff3cd1c2ffe11a027ddb9b45e5066699c8e535ff8a1d"
  license "MIT"
  head "https://github.com/router-for-me/CLIProxyAPI.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "7bcc7cbaa7d7afd9baa0a16e0a1243a97d933e76c9849460cd2dd4ef4189aac0"
    sha256 arm64_golden_gate: "9aaf3d4f032af62762cc45655dd45349ef878557a3e489179a93ef1dfbea11fe"
    sha256 arm64_tahoe:       "61e1438854a75000cd1ee1666b16dcb0a57f6cbeddcf5dd4fbaeca3e35187ebb"
    sha256 arm64_sequoia:     "130899b671b81a08d9ecee3a688f858d91fc5a21131449a726cd4a0bd331a2e5"
    sha256 arm64_linux:       "4d03ff65af98ee3c9edcaf51914db64b4aeefd7b0156ea72bf90bf6506861185"
    sha256 x86_64_linux:      "921b73851525689c97f4801ef842b8425092465fff040e442cbe9d9c8d744623"
  end

  depends_on "go" => :build

  # `test do` block needs local sockets for the login flow
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X main.Version=#{version}
      -X main.Commit=#{tap.user}
      -X main.BuildDate=#{time.iso8601}
      -X main.DefaultConfigPath=#{etc}/cliproxyapi.conf
    ]

    system "go", "build", *std_go_args(ldflags:), "cmd/server/main.go"
    etc.install "config.example.yaml" => "cliproxyapi.conf"
  end

  service do
    run [opt_bin/"cliproxyapi"]
    keep_alive true
  end

  test do
    require "pty"
    PTY.spawn(bin/"cliproxyapi", "-antigravity-login", "-no-browser") do |r, _w, pid|
      sleep 5
      Process.kill "TERM", pid
      assert_match "accounts.google.com", r.read_nonblock(1024)
    end
  end
end
