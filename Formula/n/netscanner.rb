class Netscanner < Formula
  desc "Network scanner with features like WiFi scanning, packetdump and more"
  homepage "https://github.com/Chleba/netscanner"
  url "https://github.com/Chleba/netscanner/archive/refs/tags/v0.7.4.tar.gz"
  sha256 "6ced94f5b68dce49330105e95e0a3404767c4a682822b1359db164f2db36152d"
  license "MIT"
  head "https://github.com/Chleba/netscanner.git", branch: "main"

  bottle do
    manifest_sha256 "6b5543d2eb4bd54f2a66f0a7e528616ff3693a80c73e11903976458408165544"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b5eda7f50f115c3d0a6c0ca42248a2c3b7db84d2ea0bb8e75477fd2ad9b49880"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "10b6a9bcb09c44c73945ba6e0f2884cbb0ea56f1ebaa305dc47d9008e1cafd63"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "18a78f52f0d91f1b6e9045f44678e649c3231ff0b0520c3a354d9543d11fe7a9"
    sha256 cellar: :any,                 arm64_linux:       "281839d81258332ad60a9489edffad8c6040efd273567dc0fc5d619c4d45d84d"
    sha256 cellar: :any,                 x86_64_linux:      "81f65bbc3dfc01271aadc455e8f8a984fc89b99596a72534f909630aad351b3b"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/netscanner --version")

    # Requires elevated privileges for network access
    require "pty"
    require "io/console"

    output = ""
    PTY.spawn("#{bin}/netscanner 2>&1") do |r, _w, _pid|
      r.winsize = [80, 43]
      begin
        r.each_line { |line| output += line }
      rescue Errno::EIO
        # GNU/Linux raises EIO when read is done on closed pty
      end
    end
    assert_match "Unable to create datalink channel", output
  end
end
