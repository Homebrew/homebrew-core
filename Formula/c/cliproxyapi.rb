class Cliproxyapi < Formula
  desc "Wrap Gemini CLI, Codex, Claude Code, Qwen Code as an API service"
  homepage "https://github.com/router-for-me/CLIProxyAPI"
  url "https://github.com/router-for-me/CLIProxyAPI/archive/refs/tags/v8.1.40.tar.gz"
  sha256 "96df0db189150efd29a1b2ecc1dd275fe3e299e42c6e5ff38511b755bafd3262"
  license "MIT"
  head "https://github.com/router-for-me/CLIProxyAPI.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "ef2ff9a0724da9c7a703935c3ef14b4d5dcde1990860a322934d89f31fd4662d"
    sha256 arm64_golden_gate: "8920844935bc749b53eff2d4e7f07bda6bb206b355240b222da59bd3f7526f92"
    sha256 arm64_tahoe:       "ea42c36e6d9c7181e5e703d94a4ae78fb70796192993c9831859c8bf9850bd38"
    sha256 arm64_sequoia:     "87b2c43d1d46cc2bf4857ff8cad48c762351b23a6063d1e253f7102fc1e5518e"
    sha256 arm64_linux:       "a4dd8a946fd76f8e649b17c66796556d29341404dcf41f21c6ec393e4e230712"
    sha256 x86_64_linux:      "e1156f26878f796fb025bf1d4bfe13b81ec49a2e5c3a0218cd0ea7f66130b79d"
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
