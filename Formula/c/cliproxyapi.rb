class Cliproxyapi < Formula
  desc "Wrap Gemini CLI, Codex, Claude Code, Qwen Code as an API service"
  homepage "https://github.com/router-for-me/CLIProxyAPI"
  url "https://github.com/router-for-me/CLIProxyAPI/archive/refs/tags/v8.1.17.tar.gz"
  sha256 "aa9cac8525c714e236250e5d3bf4f614e28f6befd0c3829f964fd408345641f2"
  license "MIT"
  head "https://github.com/router-for-me/CLIProxyAPI.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "72c97ff6facb5f129a04aac9d711021daaebd3a26ee6ec5b45b60bcf4fb944ba"
    sha256 arm64_golden_gate: "01288a8f5384405732338c66ac23945a9dc3f0294a8ded5437ebf930c3970ef6"
    sha256 arm64_tahoe:       "0abba17bee4371cbb6b008287918f2e6cd182e0978a0eeb08d98bcd96ffb0b3d"
    sha256 arm64_sequoia:     "225b52c442c8968be68167469b694af95b985c58cf1ef610a5de1a2d0a32ea09"
    sha256 arm64_linux:       "b83862cba05f86a828addcff790a8105009c0acfdc135540449f51824b47855a"
    sha256 x86_64_linux:      "7a073e6412462ed3362a900fbb80967b2161c16cc6e12fe2f415c4e7787a0b3e"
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
