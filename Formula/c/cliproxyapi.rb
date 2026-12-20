class Cliproxyapi < Formula
  desc "Wrap Gemini CLI, Codex, Claude Code, Qwen Code as an API service"
  homepage "https://github.com/router-for-me/CLIProxyAPI"
  url "https://github.com/router-for-me/CLIProxyAPI/archive/refs/tags/v8.1.32.tar.gz"
  sha256 "19ab1911dd96ceb6d7e128b473dbe8621a66816a8314a8ee05399d1146a1be70"
  license "MIT"
  head "https://github.com/router-for-me/CLIProxyAPI.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "d0e7350d055218638d8da41f5adce10cb9c8cb3e71df1636c909e3067c0d5505"
    sha256 arm64_golden_gate: "3cb381eb2f69438fed63f5e01857c523d7b7cbfcda476367fb4f5d257d9de480"
    sha256 arm64_tahoe:       "b73ad6eec447682dc3c9d75d2681348468f2bc216a43f0a4e7b02b21c2dd0cd7"
    sha256 arm64_sequoia:     "8ca8a331750691dee0b8db13344b76f617edd24ec84f5aeee700335862ef4181"
    sha256 arm64_linux:       "a8d040abb93d40121d7cdf6a888a0fe64e7906108c028f725d3cbadabf5bda24"
    sha256 x86_64_linux:      "9a3b3da49cdc2c848fec53c03fc1a6bf1e6159fa83a1c20d1d91b716e4089f0f"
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
