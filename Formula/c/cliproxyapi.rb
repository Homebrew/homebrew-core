class Cliproxyapi < Formula
  desc "Wrap Gemini CLI, Codex, Claude Code, Qwen Code as an API service"
  homepage "https://github.com/router-for-me/CLIProxyAPI"
  url "https://github.com/router-for-me/CLIProxyAPI/archive/refs/tags/v8.1.36.tar.gz"
  sha256 "96f45cd330c50889be2f63984ba1b828432a197c0cc9513fe6233ebd0b6fea70"
  license "MIT"
  head "https://github.com/router-for-me/CLIProxyAPI.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "df45df50bb2958552eafbc5883d912ee7f0a0a78ce6f6de02ec82f2f6b7466ec"
    sha256 arm64_golden_gate: "4f76d7d691b7882820ceed6d307676c4f7560dbc597d8934edd63dd1a7f91115"
    sha256 arm64_tahoe:       "3ecc1811d67de28d49407c8c77ed334d7cec0d5b1bbf4280ab61eef1ac3fb2fb"
    sha256 arm64_sequoia:     "91d03b21dbeab3e1ce785c22bd4f4689f0f94b4aa317fd0df74e05e12549e45f"
    sha256 arm64_linux:       "b17d5ff7d699aa0e6cceabe7c90c9db0e2a6bf4cbb661fa1e13cab5eff023d9f"
    sha256 x86_64_linux:      "33b9a2885970485ad6e89ab68b2025177acc0becbac2fcee57bf02466f66eb3c"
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
