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
    manifest_sha256 "370841f2ebe9f7de0b65645a4798bb7ea931aaf484f59020d20f7590433fef51"
    sha256 arm64_golden_gate: "6307955382f6d579e160a2d0d84b829e8a9a2e9a240745ad24f45c390b8cbef0"
    sha256 arm64_tahoe:       "4f49ff235dca18ad305a791f4888a5c57fc57df0250884dca29b7c2d5b721ac8"
    sha256 arm64_sequoia:     "8018d4f9e0d8192fc6ae97a5652b6e06394a0b6bf59ce8add369c70aa48da523"
    sha256 arm64_linux:       "3502115602f191e9caea33ed9d6c36610a0f299e11548e39f60785dc97dda0f1"
    sha256 x86_64_linux:      "2f71aca4cf8f5ab569956f3e8a3e862f758376edd52ef248f6afa7bfe278cd4a"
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
