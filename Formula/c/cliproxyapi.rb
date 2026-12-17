class Cliproxyapi < Formula
  desc "Wrap Gemini CLI, Codex, Claude Code, Qwen Code as an API service"
  homepage "https://github.com/router-for-me/CLIProxyAPI"
  url "https://github.com/router-for-me/CLIProxyAPI/archive/refs/tags/v8.1.29.tar.gz"
  sha256 "78ec2d69e97a1ea7169be81969ef8e82185d5178ac9dcd74ba3358d713678976"
  license "MIT"
  head "https://github.com/router-for-me/CLIProxyAPI.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "2eb4f730776f24058aead30ff45d7d31adada3ab16cbf704487bedd60f895611"
    sha256 arm64_golden_gate: "55c1e857f4a9c2ca01351db4661bb6e51ebc5b288463d1453b3904973b81d99e"
    sha256 arm64_tahoe:       "0af57ec2b83d2b10bb055d28cdc7748fb02a14154d761ca472824b6424175616"
    sha256 arm64_sequoia:     "e3b450b98dce8c1e7a8f56e2c2e93211efacd6e2831d6c7bc199b003df71a8bc"
    sha256 arm64_linux:       "46d1774e81c926494fc7a282c12d3c3b7ef5caa9159b3fe01759e030a0cd4c7c"
    sha256 x86_64_linux:      "f0fd8dc878ff79bdbb6d7a787bd954c1f478f2b191aebf542552341ee981018e"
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
