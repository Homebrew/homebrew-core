class Cliproxyapi < Formula
  desc "Wrap Gemini CLI, Codex, Claude Code, Qwen Code as an API service"
  homepage "https://github.com/router-for-me/CLIProxyAPI"
  url "https://github.com/router-for-me/CLIProxyAPI/archive/refs/tags/v8.1.20.tar.gz"
  sha256 "928610ce734a4addab983f072bd95a787ff59f5756b08bae9024add84992e544"
  license "MIT"
  head "https://github.com/router-for-me/CLIProxyAPI.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "39da7c120f57b05cded1f6b5afa1dde8720014885f90e26351e412bb43ca8b26"
    sha256 arm64_golden_gate: "4635747a6945d27065963405913c8fbda215d36cb4f860525540907b5ec9339a"
    sha256 arm64_tahoe:       "688f0e1b68981b660a4abd18fddf1fc1e48fc539e26877bd0f5d58762ed7ba7d"
    sha256 arm64_sequoia:     "0dc359a6514984ce58e77b4f8fd9fa2ada9c224685ce9245a62317c227706b93"
    sha256 arm64_linux:       "56def562613b7e17b0775a455b8c707ded46c3b925f1299baf22a18e24f8bc44"
    sha256 x86_64_linux:      "48f0886b4b9f4205d0885218f202cf076844a984945e5de17d7f429414e864d9"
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
