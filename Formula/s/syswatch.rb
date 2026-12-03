class Syswatch < Formula
  desc "Cross-platform system diagnostics TUI"
  homepage "https://www.netwatchlabs.com/labs/syswatch"
  url "https://github.com/matthart1983/syswatch/archive/refs/tags/v0.14.6.tar.gz"
  sha256 "a3ea52bc80c8188f0085a65588fdab6b6d852d80a159c1ba898822243d2b1aa1"
  license "MIT"
  head "https://github.com/matthart1983/syswatch.git", branch: "main"

  bottle do
    manifest_sha256 "3ba43798b02e194ee174b8654f8ea6f5e7744ee05ab0d7949425127508bf5b8b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "202cf69f18fbc99786ecabc760a51e3353ae3afed828f821b8d3fc75a7c26c20"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d0b9e5049fe97390aea30cc77c30446bf7beb38d3efb36b51f8546bdbbc1aed0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "48adb708606ee80cb8a10451b9c3ec3317863fd5ed8d788f1a08086f0e03289c"
    sha256 cellar: :any,                 arm64_linux:       "a3b9caa2d012bc0295ec966647a40899c989744ca44ada4db1da29daacef1d61"
    sha256 cellar: :any,                 x86_64_linux:      "5ef6e70c4ab3d5f4751422760c1413dde330ba0adbef5e587607073dccb900a4"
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
