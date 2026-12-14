class Cliproxyapi < Formula
  desc "Wrap Gemini CLI, Codex, Claude Code, Qwen Code as an API service"
  homepage "https://github.com/router-for-me/CLIProxyAPI"
  url "https://github.com/router-for-me/CLIProxyAPI/archive/refs/tags/v8.1.25.tar.gz"
  sha256 "7403dc29faf1d2afbc30bef87e8f6eca25b9dea8d745d53c2d16c520be05e160"
  license "MIT"
  head "https://github.com/router-for-me/CLIProxyAPI.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "b57d09544796742a9a010ad0ce515cb69add7f79405d8dcba225367b28ae067e"
    sha256 arm64_golden_gate: "6ffb757d693b7d17f8d2afb88a72a0295f07eeae6d7f25f42e5eb3debe535b3e"
    sha256 arm64_tahoe:       "717c1f4981a1d8ae72e141495715049e8da7236733b837855174a8dc924bbb18"
    sha256 arm64_sequoia:     "5e290205e63cf40abea94ca8c5e3914ded44eeb4bacdbe05f99f6ebc93b82cb6"
    sha256 arm64_linux:       "ec9129db83f756c48db6aa375574045601caea58bb7de9480dd666ad13420d35"
    sha256 x86_64_linux:      "8c38d58cd4cb537946bc8aae130102c95febaf40864e59d83f661b0bb8f9498d"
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
