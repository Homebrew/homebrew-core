class Cliproxyapi < Formula
  desc "Wrap Gemini CLI, Codex, Claude Code, Qwen Code as an API service"
  homepage "https://github.com/router-for-me/CLIProxyAPI"
  url "https://github.com/router-for-me/CLIProxyAPI/archive/refs/tags/v8.1.16.tar.gz"
  sha256 "3412609a174740c99fb2911fed8507ea32ac3e5584a148b35177b72b479a93a0"
  license "MIT"
  head "https://github.com/router-for-me/CLIProxyAPI.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "89027522dedb4296883eff724e8455f915f596e4664c540b8bc2b22f035f82fe"
    sha256 arm64_golden_gate: "2951f8a1c850b15ee039fd442b53d1a192c13342c560154565beade256684888"
    sha256 arm64_tahoe:       "0b9d8be5692aaba4da47a76aa0148e5a5a2e07e1123c9eecf67884f9e7850110"
    sha256 arm64_sequoia:     "53e140f2f9594b3c99e7916d81e726ea6fd42f7b5610dc1a277cf367ffac8b5f"
    sha256 arm64_linux:       "07fa29cea65ed91f86449a5c58bb2daafb66b8b095e77fd0e97f54a3465e7721"
    sha256 x86_64_linux:      "bd0e5ae24ef231dca676a1491db0e711cc19e5efd36796bc608d109288dbce15"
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
