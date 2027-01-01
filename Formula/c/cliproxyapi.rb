class Cliproxyapi < Formula
  desc "Wrap Gemini CLI, Codex, Claude Code, Qwen Code as an API service"
  homepage "https://github.com/router-for-me/CLIProxyAPI"
  url "https://github.com/router-for-me/CLIProxyAPI/archive/refs/tags/v8.2.0.tar.gz"
  sha256 "ff54193ac3badf61e0153a5eeed88f6f8753054a6e06039dc404b9113c7a588a"
  license "MIT"
  head "https://github.com/router-for-me/CLIProxyAPI.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "17bf1cfa96dab603c4f43ffffe6ad64e1cd3d8105d1f703962536bbdb7b4886f"
    sha256 arm64_golden_gate: "16b0557262f4e12ae4338f9325fa5d23c177950ac1f2f8d7fa55cb13dc3ef157"
    sha256 arm64_tahoe:       "ce4ef697a6876f0d2a860afe9de3bdca9b95d1249b0c5ba8974a934bcdc0bfde"
    sha256 arm64_sequoia:     "c188b8d4a6a0730134fc865b0bfb424fb8d1ba34536cfb0b248ebe75596500bb"
    sha256 arm64_linux:       "2168b090c4cb256a6426b5da766c2e412d0424a68d5b57757840882f94d170b4"
    sha256 x86_64_linux:      "6df9551871000d1bed7522b456349d08cca6a5984ba4593a774c4b428cf7d3b5"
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
