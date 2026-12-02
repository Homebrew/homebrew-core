class Cliproxyapi < Formula
  desc "Wrap Gemini CLI, Codex, Claude Code, Qwen Code as an API service"
  homepage "https://github.com/router-for-me/CLIProxyAPI"
  url "https://github.com/router-for-me/CLIProxyAPI/archive/refs/tags/v8.1.11.tar.gz"
  sha256 "d7342a03f4935d6ae8ea0b03c419aeaee045450a1066970ca980cfad92493c24"
  license "MIT"
  head "https://github.com/router-for-me/CLIProxyAPI.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "37ccecbcc9e45865045431fcac9484ad15bc2b6c71a3ccc23b6a64463af49e97"
    sha256 arm64_golden_gate: "d203e7e9f9c1b1d8cabe92be21621705c24130e7674e7880c515de7407492689"
    sha256 arm64_tahoe:       "b0413265b57e6a87c56cb2fd31c1d49dfb731e996ba9e2b681f01489c14db6f8"
    sha256 arm64_sequoia:     "801606b12a348d4bd429034ec96100d02f4365baf9b60987c1b84e6ba21334bd"
    sha256 arm64_linux:       "8c2524b51308266e4293472c497c4b7f0ca17b395e9336f710d2d160ba888a05"
    sha256 x86_64_linux:      "c68361f8b9168d3bf911fc50426a21f748b1cd72341b97c1d22cd569424f3846"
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
