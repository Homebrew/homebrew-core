class Netwatch < Formula
  desc "Cross-platform realtime network diagnostics TUI"
  homepage "https://www.netwatchlabs.com/labs/netwatch"
  url "https://github.com/matthart1983/netwatch/archive/refs/tags/v1.0.2.tar.gz"
  sha256 "aafff3b8e81433510421ab19d15df308df7c5979d01120d64d3c17eee7cefa25"
  license "MIT"

  bottle do
    manifest_sha256 "4d9cb923fffa5fde821637a8c982d2e8a4308a167691097648d5fc9bcd7dcb9b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fae472db687621401b4365b661f4c82f7037f88a02cf1262eebd5b31af8d26d7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9a363d01292a820fde274b51e55523b411b920c22c41df28c98986b88d831082"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4b49eaff8254fe16f5e73d7d17d995381a03c9df4faf2eb72a4b8cece38d5b8d"
    sha256 cellar: :any,                 arm64_linux:       "0b21089cc8036193d0d30c91cee90359c1b9ad625cb07510eb49a2a562f321cd"
    sha256 cellar: :any,                 x86_64_linux:      "9a0eaa02af1ebd8668d374d99a5e3370c7b8d1b86a12f719cd60fbdedef7f612"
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
