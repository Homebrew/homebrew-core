class FrameworkToolTui < Formula
  desc "TUI for controlling and monitoring Framework Computers hardware"
  homepage "https://github.com/grouzen/framework-tool-tui"
  url "https://github.com/grouzen/framework-tool-tui/archive/refs/tags/v0.10.1.tar.gz"
  sha256 "009698f132ea60ab834e853e30f68ddedcda74e800acd1516ff9be876e631c80"
  license "MIT"
  head "https://github.com/grouzen/framework-tool-tui.git", branch: "main"

  bottle do
    manifest_sha256 "909531da96d1745f8e1850e82dde16e2c09052b4364574d16c4e5cd8941ccf88"
    sha256 cellar: :any, x86_64_linux: "11f9db2c7f1cda599f3af5a7829d3bd7877c5c01c6b3439c57015ba871e661aa"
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
