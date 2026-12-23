class Syswatch < Formula
  desc "Cross-platform system diagnostics TUI"
  homepage "https://www.netwatchlabs.com/labs/syswatch"
  url "https://github.com/matthart1983/syswatch/archive/refs/tags/v0.14.8.tar.gz"
  sha256 "44e168ef4eb5d11ea550ae7957fbade1068cbf2a978939ddd0f28f03847f8415"
  license "MIT"
  head "https://github.com/matthart1983/syswatch.git", branch: "main"

  bottle do
    manifest_sha256 "dbd412bc611ab6f4b53ea94a67a6c8844a9dc8ad74283ee87826696f22416798"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a46b26ea50cddba5fb403b1f5d24e5ff1e5e9fd0692605eb87210a1c0767422a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c4e2b340ea724d35c29e5107d42217530e48ec29d16e3d47f138bdb763f688d8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0ec9d8e606cd2f637b00e4723bd70e604d2e2d9506ad43022b5b951b819a0dfe"
    sha256 cellar: :any,                 arm64_linux:       "743341cf0664ccd31f2f3c74b82624f8e9efc3a163d52f60c2b475b93aedd53f"
    sha256 cellar: :any,                 x86_64_linux:      "c90f59ec197d6f8be07b960ea289e583751166ebc0ddc55ffe44863cbd086731"
  end

  depends_on "rust" => :build

  on_macos do
    depends_on arch: :arm64 # test fails on Intel macOS
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    require "pty"
    require "io/console"

    ENV["TERM"] = "xterm"
    output_log = testpath/"output.log"
    PTY.spawn(bin/"syswatch", [:out, :err] => output_log.to_s) do |r, w, pid|
      r.winsize = [80, 130]
      sleep 2
      # bring up help dialog
      w.write "?"
      sleep 2
    ensure
      Process.kill("TERM", pid)
    end

    output = output_log.read.scrub
    assert_match "Services", output
    # match text in help dialog
    assert_match "Procs tab", output
  end
end
