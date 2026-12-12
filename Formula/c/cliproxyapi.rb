class Cliproxyapi < Formula
  desc "Wrap Gemini CLI, Codex, Claude Code, Qwen Code as an API service"
  homepage "https://github.com/router-for-me/CLIProxyAPI"
  url "https://github.com/router-for-me/CLIProxyAPI/archive/refs/tags/v8.1.21.tar.gz"
  sha256 "4533ec075c77d5c6e23fcdbb9146c619ee8bcf8c590fd74813b7c91f442c92fe"
  license "MIT"
  head "https://github.com/router-for-me/CLIProxyAPI.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "df4956c33cd2fdf4e3fbcad9c84d699dc4d06e01ac2fba8b85906a7f9036787d"
    sha256 arm64_golden_gate: "fcddda71887f8944a093236a5a6689f5592377c02fbe0074b055767bb5eeba42"
    sha256 arm64_tahoe:       "8b0f266591f0c6e66b07cfbbec75a6e6c63863b0ad2fc10a871ff1f2a59ab816"
    sha256 arm64_sequoia:     "c04df5b9de6131e36530e63b498b75e12a17a65bd0dcf4b211790bcea3279eb9"
    sha256 arm64_linux:       "a42aaee1415a7c0cd267e1e37532ec444705aab67031c59049ce2c2ff63289ff"
    sha256 x86_64_linux:      "c65bb6da12a366a64836712555d7dbcf09ef6e59870fc87372a0bbeb35f919ff"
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
