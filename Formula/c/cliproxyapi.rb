class Cliproxyapi < Formula
  desc "Wrap Gemini CLI, Codex, Claude Code, Qwen Code as an API service"
  homepage "https://github.com/router-for-me/CLIProxyAPI"
  url "https://github.com/router-for-me/CLIProxyAPI/archive/refs/tags/v8.1.35.tar.gz"
  sha256 "9db261b2fb03fd7f05b39d3fe1be0b252d43f39c2bdcd9c239951aec7ee087b9"
  license "MIT"
  head "https://github.com/router-for-me/CLIProxyAPI.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "355d945b1042544f6fea2a4c06a533f6e04d9cb57598baefedf53033d28ce29d"
    sha256 arm64_golden_gate: "891b29d90d135559aa6af843d51ac035d05ab2cc55b8ba39908276ac009d8e92"
    sha256 arm64_tahoe:       "c54e44b88a4410bddb38fa0715be8062683ad18104096d935c6c03bd80346008"
    sha256 arm64_sequoia:     "c0738376a664b6c81f0e0e91fce86e05943ee527732ad99fe84ee4f3d46d26bc"
    sha256 arm64_linux:       "a301cd396da2a89aa96f10825dee6274f186560df671190938be9c0a4413151a"
    sha256 x86_64_linux:      "8080f332b2ce074519912ac3cd7895aeb73fde9aac2e5932ef8ab7895883db71"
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
