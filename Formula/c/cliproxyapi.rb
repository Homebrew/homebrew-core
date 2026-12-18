class Cliproxyapi < Formula
  desc "Wrap Gemini CLI, Codex, Claude Code, Qwen Code as an API service"
  homepage "https://github.com/router-for-me/CLIProxyAPI"
  url "https://github.com/router-for-me/CLIProxyAPI/archive/refs/tags/v8.1.31.tar.gz"
  sha256 "141ee26dd9e289c16ac01817c935972e204a7f6fdef94987093b59db2d65c252"
  license "MIT"
  head "https://github.com/router-for-me/CLIProxyAPI.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "5015e71764edeac7894edb83d6f226b0a51a9b0fecbf5723c7173eef424de387"
    sha256 arm64_golden_gate: "6c5b4984e5f98ddd4418ac9c69d9222ab4a99ddfd8d518d67a9678444169232f"
    sha256 arm64_tahoe:       "a3d778b234afcf7fc20ced7d62aa4831e5e599b4b1ec63642ed9c78474ca7bfc"
    sha256 arm64_sequoia:     "db36d470b3ffe9ef6e50e912e8a1631eefd776bb52094523a6c45ab12436980d"
    sha256 arm64_linux:       "07a2a31e0df8878932dc3f05ab634544257cffe54bdc8cfc9f944d23578ff67b"
    sha256 x86_64_linux:      "439c841a060aaa666c210c7a6237e04f1ebe2fb5428549cb1a2ec093927df09d"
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
