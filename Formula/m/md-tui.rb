class MdTui < Formula
  desc "Markdown renderer in the terminal written in rust"
  homepage "https://github.com/henriklovhaug/md-tui"
  url "https://github.com/henriklovhaug/md-tui/archive/refs/tags/v0.13.2.tar.gz"
  sha256 "fb09379bea29901688f4bd5dc813453e6420f0efe35a901ff8124c7affd67521"
  license "AGPL-3.0-or-later"

  bottle do
    manifest_sha256 "d883d3f39c9dd22783c60a0fb870d5fc51ab0a328ae444c2fe81d2a4c417cb92"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "375a4937808f7956d31bdbfccffa6525a721af635bed5288e57bc267bb71bf48"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6a6ad230cb8eb198dedcefde69fdf7c70c71e1a867000c342602aaba4f188bfb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "34d5a0aa1f8b023d97992dea28763835e3bef983b38c186976ff26a7e47987d8"
    sha256 cellar: :any,                 arm64_linux:       "8fdd1128d69146c606dccae45e35ad9070146db04e2d9123a7caae5e4fa60aff"
    sha256 cellar: :any,                 x86_64_linux:      "5f892cb4fec1ee9cd08a3e0a5131362199c91ce9ce595b26d1d422b3697cb797"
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
    require "pty"
    require "io/console"

    (testpath/"test.md").write "# Hello World"
    PTY.spawn(bin/"mdt", testpath/"test.md") do |r, w, _pid|
      r.winsize = [80, 43]
      sleep 1
      w.write "q"
      assert_match "Hello World", r.read
    rescue Errno::EIO
      # GNU/Linux raises EIO when read is done on closed pty
    end
  end
end
