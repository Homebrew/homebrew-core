class Nak < Formula
  desc "CLI for doing all things nostr"
  homepage "https://github.com/fiatjaf/nak"
  url "https://github.com/fiatjaf/nak/archive/refs/tags/v0.23.0.tar.gz"
  sha256 "39310e021e47e9a4dda755be3d28c265583733feef63c8f39ea0266f30ca2f5e"
  license "Unlicense"
  head "https://github.com/fiatjaf/nak.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "15238b957ef286b49fbc4c8cff7e23c9e238ddb13062b9e189e525f4a8114855"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a6f0344ca719cd91434972fbf757ce9685db7a99c174547f0bdf1f8328112866"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a6f0344ca719cd91434972fbf757ce9685db7a99c174547f0bdf1f8328112866"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a6f0344ca719cd91434972fbf757ce9685db7a99c174547f0bdf1f8328112866"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e739fdac2ced20365aff2f0112074d859d90b01b9f27993bbbb7ee71da311bb2"
    sha256 cellar: :any,                 x86_64_linux:      "0a334dca70fa7ef984648ee3d737211cb7d5e06c5aa2c618e27722efee7d3a09"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}")
  end

  def shell_output_with_tty(cmd, expected_status = 0)
    return shell_output(cmd, expected_status) if $stdout.tty?

    require "pty"
    output = []
    PTY.spawn(cmd) do |r, _w, pid|
      r.each { |line| output << line }
    rescue Errno::EIO
      # GNU/Linux raises EIO when read is done on closed pty
    ensure
      Process.wait(pid)
    end

    assert_equal expected_status, $CHILD_STATUS.exitstatus
    output.join("\n")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/nak --version")

    assert_match "hello from the nostr army knife", shell_output_with_tty("#{bin}/nak event")
    relay_output = shell_output_with_tty("#{bin}/nak relay listblockedips 2>&1", 123)
    assert_match "failed to fetch 'listblockedips'", relay_output
  end
end
