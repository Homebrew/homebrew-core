class Dekit < Formula
  desc "Process manager for dev and prod"
  homepage "https://dekit.run"
  url "https://github.com/pvolok/dekit/archive/refs/tags/v0.12.1.tar.gz"
  sha256 "b2ee76d7d0f1deedec7be9b08381def818996617398813f8fa3be8cfc7983190"
  license "MIT"
  head "https://github.com/pvolok/dekit.git", branch: "master"

  bottle do
    manifest_sha256 "53433115c871db2981ae312a5a9cf8a0082dbab1185c34ca855552192152383d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "75ca4d837c837d27986df3cece96ce83bb26ef7cd9d0928906d4d6562b78f7cc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2e27351ea213de834f47e20d291505870ddec01db6c17393ae39a4edd34470ca"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a994046adede1712ef93f9a9e2d786a5d8d499062a488fd681e0768d49b8fb26"
    sha256 cellar: :any,                 arm64_linux:       "72edecb92509b8211bcaaefdf9fdfa8be8d142f463a096d1021a90ab33c049db"
    sha256 cellar: :any,                 x86_64_linux:      "c22fa389cd63e1a96609cadc62310f5b896af89e14d18ecb55a3725d91630e2b"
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
