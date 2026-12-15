class Dekit < Formula
  desc "Process manager for dev and prod"
  homepage "https://dekit.run"
  url "https://github.com/pvolok/dekit/archive/refs/tags/v0.12.0.tar.gz"
  sha256 "4b49b714cf96fc54ee4834456ce39e90134e5a2c04e98bd34b2109e466cb38a7"
  license "MIT"
  head "https://github.com/pvolok/dekit.git", branch: "master"

  bottle do
    manifest_sha256 "9d62919b1a4e7619a0b6e8b8fa01b5242e230046a9664ab72af030860ce181f0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "acb884bed2bf75b1b9f9271144f756dbabfc58c3f41091beb15c4a353bbd3a96"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9f54d10d9fee1403577b235d0e74c2640472babfe28d3f068c432d7d565df23f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0bbdee69757a7204469800629bfc6c56fa4083146e29ecd27b52ab0e89edd732"
    sha256 cellar: :any,                 arm64_linux:       "306fb841976cecd7b669a32699e77c04de27f94d82656d8cc017a54c89cfbdea"
    sha256 cellar: :any,                 x86_64_linux:      "9a0846d2095c7a7346d7aed5d872593530aefaac30ec558b7b5b57e4be14a501"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "src")
    # `dekit` symlinked as `mprocs` runs mprocs cli
    bin.install_symlink "dekit" => "mprocs"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/dekit --version")
    assert_match "Usage: mprocs", shell_output("#{bin}/mprocs --help")

    require "pty"
    begin
      r, w, pid = PTY.spawn("#{bin}/mprocs 'echo hello mprocs'")
      r.winsize = [80, 30]
      sleep 1
      w.write "qx" # q opens the quit menu, x stops everything
      assert_match "hello mprocs", r.read
    rescue Errno::EIO
      # GNU/Linux raises EIO when read is done on closed pty
    end
  ensure
    Process.kill("TERM", pid)
  end
end
