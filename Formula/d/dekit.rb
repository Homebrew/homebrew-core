class Dekit < Formula
  desc "Process manager for dev and prod"
  homepage "https://dekit.run"
  url "https://github.com/pvolok/dekit/archive/refs/tags/v0.11.0.tar.gz"
  sha256 "43f61dbc58ae923395f4b1d832a60e68a7118b03b7b524190a89c5159d5ded84"
  license "MIT"
  head "https://github.com/pvolok/dekit.git", branch: "master"

  bottle do
    manifest_sha256 "07b53d235357ad2d3e248aebc4133476b7a38c13c63b570cc450bcca47de6e8b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "277530471f609ed7acfd18da643a8e31a42cbd43435fba090e9ba05514c6be71"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "773273d1aec6f897a85fdaa178457f1a158b456815468dce33c7e581d01a745f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "22cd3f597d4be2ff292e6242a5f41476b2d6a280d441d9bc2427f116f061c7a5"
    sha256 cellar: :any,                 arm64_linux:       "76de095ceed8bf2d200b2c05b2f24414a87f7fd47ddc1a02005e6b6dbb78ee57"
    sha256 cellar: :any,                 x86_64_linux:      "c3738df4c560814899fd2667ec6869d931381bd08f69b71fd6ce27bc94bc3c2a"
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
