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
    manifest_sha256 "7205aa3054d695321dbb83e2c16577848c967a1a9f54b42479c076b15c68887c"
    sha256 arm64_golden_gate: "201caf8d25a2aba930f5dfe5c65b7ebe2f19b154148e3340dbe5e2e1bb43be5f"
    sha256 arm64_tahoe:       "f4db3b03d8ea24c72780878b729c7cea41c5bcb7a085d8870aeb4c7bf61cfea6"
    sha256 arm64_sequoia:     "415cb3590188946855136385c8ecc450e917d0c1293458fe72907f7fbfe09db6"
    sha256 arm64_linux:       "77f3c5ec5e6adc39189e6f9056add4a222c44e02b30b2b033356d0aedd17c7ca"
    sha256 x86_64_linux:      "984d5eb60dfa12ef6da79fa5df0e73a605d6a00f4aade3f297f21fa1cfcd6be7"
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
