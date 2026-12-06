class FrameworkToolTui < Formula
  desc "TUI for controlling and monitoring Framework Computers hardware"
  homepage "https://github.com/grouzen/framework-tool-tui"
  url "https://github.com/grouzen/framework-tool-tui/archive/refs/tags/v0.9.0.tar.gz"
  sha256 "1b003d106c594e1ff46f0ee2a5642460c21a585f278be7a5499f7eee6b085800"
  license "MIT"
  head "https://github.com/grouzen/framework-tool-tui.git", branch: "main"

  bottle do
    manifest_sha256 "2c58989d5449141d513d776047b88d28380c62aabc96e0c52e658e47b120dcbb"
    sha256 cellar: :any, x86_64_linux: "96df4b16cfebefd604fc03b22892ed725763e1169bf1f0226777a32be043d39e"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on arch: :x86_64
  depends_on :linux
  depends_on "systemd" # for libudev

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    # framework-tool-tui is a TUI application
    assert_match "The application needs to be run with root privileges",
      shell_output("#{bin}/framework-tool-tui 2>&1", 1)
  end
end
