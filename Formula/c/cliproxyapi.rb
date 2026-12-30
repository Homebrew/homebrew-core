class Cliproxyapi < Formula
  desc "Wrap Gemini CLI, Codex, Claude Code, Qwen Code as an API service"
  homepage "https://github.com/router-for-me/CLIProxyAPI"
  url "https://github.com/router-for-me/CLIProxyAPI/archive/refs/tags/v8.1.41.tar.gz"
  sha256 "342bfc8075e3cd4a9c0072f4483def45ed005e074593bcb36b29beebdf8b8e19"
  license "MIT"
  head "https://github.com/router-for-me/CLIProxyAPI.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "1de969667abb7f188def337c3d4581e7a741d69d726e6fbe1596b448168089fb"
    sha256 arm64_golden_gate: "8aaf40ed03cff9f197bf90f8c035d47176b7b63a49c391694d415cff6db3c008"
    sha256 arm64_tahoe:       "f29c13ccc97100e1795dbdb047a0b13cad4204ad2da224df048cc2d72dbc603c"
    sha256 arm64_sequoia:     "bc83d954c30cd8fe64a2da280391d2f41f548f9f94810f53fabb269be3ff53d3"
    sha256 arm64_linux:       "3830250caf55af4ba1691e1f312a58b116e4d5b3db1626ccb965454b22e27f51"
    sha256 x86_64_linux:      "d26c35d2ac8499af109fb907b10b3df5c8f8035eea5acb65e01f3fe76e375793"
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
