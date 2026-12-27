class Cliproxyapi < Formula
  desc "Wrap Gemini CLI, Codex, Claude Code, Qwen Code as an API service"
  homepage "https://github.com/router-for-me/CLIProxyAPI"
  url "https://github.com/router-for-me/CLIProxyAPI/archive/refs/tags/v8.1.39.tar.gz"
  sha256 "28e227d98933b51304826e6c0c751c7f9b9b303e9686ff2f94ec4fac738690b5"
  license "MIT"
  head "https://github.com/router-for-me/CLIProxyAPI.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "2dbb2cc82d3ad0bd11a37156c48cee03544b5fef400df07a4818b61fa066b06a"
    sha256 arm64_golden_gate: "84685b1d5a46076a7756504ed0c528b2d29204ed53b1d18c200de3365a479243"
    sha256 arm64_tahoe:       "eb5c9bb21ec0e29eb29071cd08d36063340f4e70427a157e5e2e4227c23779fd"
    sha256 arm64_sequoia:     "228d77895678b37949b36a819f1276a22b0d863f092d9d95b538ac0d855a0ccf"
    sha256 arm64_linux:       "9feba44adc40bde417ff03cedf766b56bc00a84c62be0d2845c2eadbcfeab0a2"
    sha256 x86_64_linux:      "ba12605a92d1254767539b24fb1aa7b7521b0fec93da7ec7793cfe2411abaa6a"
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
