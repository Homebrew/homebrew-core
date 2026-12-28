class MdTui < Formula
  desc "Markdown renderer in the terminal written in rust"
  homepage "https://github.com/henriklovhaug/md-tui"
  url "https://github.com/henriklovhaug/md-tui/archive/refs/tags/v0.13.0.tar.gz"
  sha256 "e7c8ca65f909a232ed7bd90335e04faf47025486abb2aaf395f1fbaadb174cce"
  license "AGPL-3.0-or-later"

  bottle do
    manifest_sha256 "ea11a745118f2a1ca4ac1f4c32b9b7dd843a67c1fb6007d2664ebe751d7ae6fb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "83ca3e51de30a61a11ffdf7d68a25264dfd13395a6e0038667bbd1712bc8a326"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "74de48a0a95c0f65fa8821d15517dd83b77d4337ca031543e9d4a3bab05ff223"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fc955dde6ee8949c70dae9ed26479ed04e0fddb0abe4a01b0f7c21d570e10c68"
    sha256 cellar: :any,                 arm64_linux:       "f7db08ef20049f544438fe2a2e15ec12be621c472623c5af67213f0e5aa7594e"
    sha256 cellar: :any,                 x86_64_linux:      "a5fbff8d4008f142c71393552d8f909577e2a4e3c854ad376c604bad021d746d"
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
