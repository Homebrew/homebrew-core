class Cliproxyapi < Formula
  desc "Wrap Gemini CLI, Codex, Claude Code, Qwen Code as an API service"
  homepage "https://github.com/router-for-me/CLIProxyAPI"
  url "https://github.com/router-for-me/CLIProxyAPI/archive/refs/tags/v8.1.27.tar.gz"
  sha256 "5f0723f5d125cad921bb19f10d89432d586dee118a7ffebb3c6142bd1b289d38"
  license "MIT"
  head "https://github.com/router-for-me/CLIProxyAPI.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "571a236bf3bd2b3492495e9c7dbb7e8049d173916d8cf2fa761625bcfc421843"
    sha256 arm64_golden_gate: "453882f05b7e1bfad8f4f925267e875f8a1ce1d2dd4ab5301c7b4aca6bfd7864"
    sha256 arm64_tahoe:       "35c70e605467594f9a268b0f12595bb736a63b10c3df27fb9757f9d60fb4027a"
    sha256 arm64_sequoia:     "abf1c79a3b0f1e092090ace65d006f84ee36619f0f02b91e99fcb436ae689212"
    sha256 arm64_linux:       "ffa4514a5aa6c32e154fe613716a844ee65b20d98e0db128710719f64e6dc0fa"
    sha256 x86_64_linux:      "f811dc90fb0bb9f4adbee346f7b500a1c1f89b76ccbdca4524320b3ef0f8fe30"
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
