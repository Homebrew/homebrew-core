class Cliproxyapi < Formula
  desc "Wrap Gemini CLI, Codex, Claude Code, Qwen Code as an API service"
  homepage "https://github.com/router-for-me/CLIProxyAPI"
  url "https://github.com/router-for-me/CLIProxyAPI/archive/refs/tags/v8.1.38.tar.gz"
  sha256 "4bde6ac3543d0a980de61d0d7393c0be3403de010e15a82deb40eca627127353"
  license "MIT"
  head "https://github.com/router-for-me/CLIProxyAPI.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "f651d55cc82ad55c14a3dfcf70fc440087b6ef574b1def3dddf2a5dfb9daa9c5"
    sha256 arm64_golden_gate: "46855ef6aa0860ef2f3e96b1f5f007d788c7bd13460e8efa7c898157aa71fcfe"
    sha256 arm64_tahoe:       "d56ffc9ba8ea9a647c765935e2f912b623aaf0733ee59729413035ef8661453c"
    sha256 arm64_sequoia:     "fba7846c1484f802381dd2c61f3e208d02eb261aefab91d24534b02c436d0bc5"
    sha256 arm64_linux:       "8a601abebbeb2cfc20106713b88cfbb35c686efbb612a3867520620faf191bb4"
    sha256 x86_64_linux:      "2925ab261c7ec0782bf2883877bc7ef435bbead1e60511e51ccbee53fe65abee"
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
