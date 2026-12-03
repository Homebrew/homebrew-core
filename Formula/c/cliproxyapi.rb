class Cliproxyapi < Formula
  desc "Wrap Gemini CLI, Codex, Claude Code, Qwen Code as an API service"
  homepage "https://github.com/router-for-me/CLIProxyAPI"
  url "https://github.com/router-for-me/CLIProxyAPI/archive/refs/tags/v8.1.12.tar.gz"
  sha256 "2b1e797fb051032e748097f0476edb1f0c007aa6ca8c45028fabadfcde2962f8"
  license "MIT"
  head "https://github.com/router-for-me/CLIProxyAPI.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "fb7d3d2059fc86fd0de99e8f4ac84f3e9cd4cd4ce91dec117f62e36ff2ae5a4a"
    sha256 arm64_golden_gate: "c0c47a6ad53bd3e5caa0a60a6fbb1ef4a010e12c996145bacd2ebcc2a3a21c0b"
    sha256 arm64_tahoe:       "4d70a671dfb3531815d5270a05f9e145b8c9e459be47f87eece52d39d7b8fbd9"
    sha256 arm64_sequoia:     "2c7560229aa79a77869da8a4c53b45ed5060dfc4f6d95ea862f6ff505e7a7fa2"
    sha256 arm64_linux:       "c7d011e1c14964b2de063087830c0195cb79be8dfedf0a82d41b4280e23fc921"
    sha256 x86_64_linux:      "ff86c2fb4cad5c07b47ccb3cebfd81ba868bdd72b52d1ecbe40030681800a2ce"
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
