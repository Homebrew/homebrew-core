class Cliproxyapi < Formula
  desc "Wrap Gemini CLI, Codex, Claude Code, Qwen Code as an API service"
  homepage "https://github.com/router-for-me/CLIProxyAPI"
  url "https://github.com/router-for-me/CLIProxyAPI/archive/refs/tags/v8.1.19.tar.gz"
  sha256 "aca15cb4774df6c6eb93667b36c7a322099a83d249ea5283131caaf6370fd2fa"
  license "MIT"
  head "https://github.com/router-for-me/CLIProxyAPI.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "1b0ccfa2042c9c8b32c9021a07d1dd1efea354d1a22d3e4a898730533319e5bc"
    sha256 arm64_golden_gate: "06b785296d3102c9ac69c0737e9da65525546ebfb96d9f6fc9668a93e71f6ff8"
    sha256 arm64_tahoe:       "ebbd3f3c5119ab32bc66f26c1c6ddd38937edee3c4a0ac7afa71d63b173539cf"
    sha256 arm64_sequoia:     "3ccbf605469b712c596814222e9a25a9dfc6506a43e5cfa46b8f062da667e2d3"
    sha256 arm64_linux:       "f762fe28e8995b63b41bd875180d93f922989d2a4179e15fcebfbfdf7a15d206"
    sha256 x86_64_linux:      "41b1ad63133fe9795ec10a7ad73f0a5af68c0b6a8faf12d3204b9664168048c4"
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
