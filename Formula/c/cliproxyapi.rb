class Cliproxyapi < Formula
  desc "Wrap Gemini CLI, Codex, Claude Code, Qwen Code as an API service"
  homepage "https://github.com/router-for-me/CLIProxyAPI"
  url "https://github.com/router-for-me/CLIProxyAPI/archive/refs/tags/v8.1.33.tar.gz"
  sha256 "8c9509251b0e184c7098205256ac58ae89344cef39994b1054b3d196ef7ebc94"
  license "MIT"
  head "https://github.com/router-for-me/CLIProxyAPI.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "fe8259a513d1051cd2c2a086a66750243f76616dfb21eb1e7dec7c2b4633f445"
    sha256 arm64_golden_gate: "1b6a853b12502a1409f394ca6c8b3c0c88c8dfe28a06e87533f898e3f943b5d8"
    sha256 arm64_tahoe:       "6051316d5c3c82105af2f833abc771bb69fc8f6cac49df7d67ecc0205e5be7c7"
    sha256 arm64_sequoia:     "9ed680c01a443bb328fa97d625a5b01d73801413e09ef879e2389b349cc41154"
    sha256 arm64_linux:       "221eb696129049d328a1918dc80a34474941d0298b268d05f4af644d4a78ed21"
    sha256 x86_64_linux:      "66c439a7766b1cf5c92e62bdf61792e0f7b19575572b5a224f900ec55e2084a8"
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
