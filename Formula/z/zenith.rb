class Zenith < Formula
  desc "In terminal graphical metrics for your *nix system"
  homepage "https://github.com/bvaisvil/zenith/"
  url "https://github.com/bvaisvil/zenith/archive/refs/tags/0.15.2.tar.gz"
  sha256 "3e0d0a83f9f13d50dbdad325aa9614c14e8208c188d80c3979afcec249daee81"
  license "MIT"
  version_scheme 1
  head "https://github.com/bvaisvil/zenith.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "952d46857b19c0b77db9d03ac14f5e6c1577f4cc4ec464f1f3de1f8d8d01ac35"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a2dd2e9ac88506ecaf12cd58dc166dda096062df107b010e9d187645ebbe9066"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "891c50535144c1d572881aaee4bd36cd5ec4b58c33332ef82db059813181bbe8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bda53f74c3e7de0f583047c1ddedfb447386743145f3bb1f3b0199b7f28032d3"
    sha256 cellar: :any,                 arm64_linux:       "f87821aaef1c18abeebb189f5df284eb26d555f3b2e6b0ae160c3e046391b0a8"
    sha256 cellar: :any,                 x86_64_linux:      "7863defd631496c05abf9d8db606ce9e3dc66be8af2adfffea69d6bd41cbb97e"
  end

  depends_on "rust" => :build

  uses_from_macos "llvm" => :build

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

    (testpath/"zenith").mkdir
    cmd = "#{bin}/zenith --db zenith"
    cmd += " | tee #{testpath}/out.log" unless OS.mac? # output not showing on PTY IO
    r, w, pid = PTY.spawn cmd
    r.winsize = [80, 43]
    sleep 1
    w.write "q"
    output = if OS.mac?
      r.read
    else
      (testpath/"out.log").read
    end
    assert_match "PID", output
    assert_match "CPU", output
    assert_match "MEM", output
  ensure
    Process.kill("TERM", pid)
  end
end
