class Cliproxyapi < Formula
  desc "Wrap Gemini CLI, Codex, Claude Code, Qwen Code as an API service"
  homepage "https://github.com/router-for-me/CLIProxyAPI"
  url "https://github.com/router-for-me/CLIProxyAPI/archive/refs/tags/v8.1.37.tar.gz"
  sha256 "2bb0a985b932c2065e44d1701aa66e8fadcfcae1292f891896c5ca6b8a8aa257"
  license "MIT"
  head "https://github.com/router-for-me/CLIProxyAPI.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "0cfdab57dc1003cc5a8aecfc444112b9ae6e43b017d855ca0d791ca7135a2200"
    sha256 arm64_golden_gate: "665108ad7f57158476da9744ebaa71c6884ef653ceacc62f606913eb98381cf3"
    sha256 arm64_tahoe:       "6e687371e5064c75b93c5eb19cd3684ad3ffffc792a48b7e6a6a8ecf641c88dc"
    sha256 arm64_sequoia:     "930f12c5d5ac921634ef0452cd260e321fe7350cde7ba5401b957a9d4e7a2dd3"
    sha256 arm64_linux:       "01cd8f44854a222dd2e1deaeb056da514049e784cd118a56492bf65cf971cee8"
    sha256 x86_64_linux:      "7d23be8fd39e812781b15b67e2afde0637ed034f824529414ca585366ecb1286"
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
