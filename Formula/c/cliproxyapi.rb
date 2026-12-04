class Cliproxyapi < Formula
  desc "Wrap Gemini CLI, Codex, Claude Code, Qwen Code as an API service"
  homepage "https://github.com/router-for-me/CLIProxyAPI"
  url "https://github.com/router-for-me/CLIProxyAPI/archive/refs/tags/v8.1.15.tar.gz"
  sha256 "a216fa93b889fc22a8d152e5cfda3a934971393c4fcc5789c396bae0eccd497d"
  license "MIT"
  head "https://github.com/router-for-me/CLIProxyAPI.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "05d94b36172e187e8fbbb7f42c6cc549138168c4cc59ed0f61b9380320ee0853"
    sha256 arm64_golden_gate: "7a7a16d6ba2696523fd5204c2c38cd98276172324f47f910867dd757848fecbb"
    sha256 arm64_tahoe:       "c92694ef7efc5ab35cc1d77f4758e06ceb5cfc4b7de4fdd918d339cad35a2511"
    sha256 arm64_sequoia:     "16d07d09da7b8c491912b579b1b3b8b46000277879456bad1e4c667b92ee627d"
    sha256 arm64_linux:       "48c62b72caa90d092b56fd75ae3bc67bcc983c958eef9847f5ccfe0c8d803a2f"
    sha256 x86_64_linux:      "30b15b1282c170420118d165b0e1d6d318f0b734d72943364be81d794d7bdc6a"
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
