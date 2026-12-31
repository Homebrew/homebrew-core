class Cliproxyapi < Formula
  desc "Wrap Gemini CLI, Codex, Claude Code, Qwen Code as an API service"
  homepage "https://github.com/router-for-me/CLIProxyAPI"
  url "https://github.com/router-for-me/CLIProxyAPI/archive/refs/tags/v8.1.42.tar.gz"
  sha256 "6cec34e524c89df9a9b0aa7a1e3bdb9f26c9591afbb086d156aaf73e50f8a740"
  license "MIT"
  head "https://github.com/router-for-me/CLIProxyAPI.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "296f011b918fa20d41444b8e333509da9111f07cdb0cb1923b21c2165cc93298"
    sha256 arm64_golden_gate: "8ac5ccfb08454b1f52be3fc966f409a67c1cb2ae928861a7b813c366dbe46a62"
    sha256 arm64_tahoe:       "5d89fe143519704f4dd091788fc62dc49ef33fa391a65d9988f7efa8b4802496"
    sha256 arm64_sequoia:     "dff98d62f690db1ae249cda117f6208de101703396d2d01f9bdf1dfbfda23a07"
    sha256 arm64_linux:       "e6d86aaf42d09eb72f095bb3b108f2977da01416221afbb8b3268a612cc9a2d3"
    sha256 x86_64_linux:      "8eca1ce578cbf07ce9ab58d91a30d5f4d4e12f19713298270ac074752328a680"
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
