class Netwatch < Formula
  desc "Cross-platform realtime network diagnostics TUI"
  homepage "https://www.netwatchlabs.com/labs/netwatch"
  url "https://github.com/matthart1983/netwatch/archive/refs/tags/v1.0.2.tar.gz"
  sha256 "aafff3b8e81433510421ab19d15df308df7c5979d01120d64d3c17eee7cefa25"
  license "MIT"

  bottle do
    manifest_sha256 "71e862672ce6e8b17746c0fc5b8530309efe1d4355f069b90eb0a15355932566"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4079eb374f6e3414dbb63acbdad24f53031db250f15c9d93c83c787242b9a532"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c4f86ed81ee6e12af46bbfdefe06f5c4ef924c6bd6cfc56177e1ce0d45e009e7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e20baa89174d4d445475c206d8587d861b993325228c365040a7851a0f29d8dc"
    sha256 cellar: :any,                 arm64_linux:       "1603861397244a2b5a5f4b6f261f4ff90f77ea05533c86b3dd4def2933c24a92"
    sha256 cellar: :any,                 x86_64_linux:      "e1da37072391bdf1640cb6b9b084091567fb4e2a28a3a49bec1f8612e7e7637b"
  end

  depends_on "rust" => :build

  uses_from_macos "libpcap"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    Open3.popen2("script", "-q", "screenlog.ansi") do |input, _, wait_thr|
      input.puts "stty rows 80 cols 130"
      input.puts "env LC_CTYPE=en_US.UTF-8 LANG=en_US.UTF-8 TERM=xterm #{bin}/netwatch"
      sleep 1
      # bring up help dialog
      input.puts "?"
      sleep 1
      input.close
    ensure
      Process.kill("TERM", wait_thr.pid)
    end

    screenlog = (testpath/"screenlog.ansi").binread
    assert_match "topo", screenlog
    # match text in help dialog
    assert_match "Toggle this help overlay", screenlog
  end
end
