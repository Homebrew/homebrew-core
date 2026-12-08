class Cliproxyapi < Formula
  desc "Wrap Gemini CLI, Codex, Claude Code, Qwen Code as an API service"
  homepage "https://github.com/router-for-me/CLIProxyAPI"
  url "https://github.com/router-for-me/CLIProxyAPI/archive/refs/tags/v8.1.18.tar.gz"
  sha256 "6491c6c7fd74adb6cff7e828cb2e37102c24d08ab6fa7a1b9105b8f676ed884f"
  license "MIT"
  head "https://github.com/router-for-me/CLIProxyAPI.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "eae3453add12375e457b2408ec13b63acdb97252fd1d7df8f0d2253e6f0176c7"
    sha256 arm64_golden_gate: "eb53841eab2f4dfee72a1663134e13d180513ecb4b1b30543d372bacd2dde6f6"
    sha256 arm64_tahoe:       "8b808080275420cab001c9a57051ddbf4ea7a50cf953b737a1db9bd5fd8c438c"
    sha256 arm64_sequoia:     "63c9aa1a5e2dd741186b1034ab0c5db3e3c951e932bc7685c268d9eff749e72b"
    sha256 arm64_linux:       "afeac86b8489026211b8fe5b40b5ba6c5dcc5f3fb4cc322759ed16caf4e1b006"
    sha256 x86_64_linux:      "0275651bbd51e56aa0498d4972b4d62e0e2871f30fe708007253132de0709b5f"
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
