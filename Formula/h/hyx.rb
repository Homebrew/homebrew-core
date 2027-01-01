class Hyx < Formula
  desc "Powerful hex editor for the console"
  homepage "https://yx7.cc/code/"
  url "https://yx7.cc/code/hyx/hyx-2027.01.01.tar.xz"
  sha256 "b0cc9333e266568c8cfbc1f83e8c3435103b278cdeea747abe79f3ee883c5e9a"
  license "MIT"

  livecheck do
    url :homepage
    regex(/href=.*?hyx[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "1c72d9bb29bbfdfd2eb69eefd7ce3fc25f9bdd26f72fe90f618ff1f66f5602ae"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d8f0279ca4f42ac45e3fe28b1348efd622aa1e175943a84e932ff8d0a0aa36b8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6c429a64c8975ba597a7bfe62f7c2f35e8783262b0f6f46230fa3bd3d33f9464"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fefa177eebe33f500410d4639a2754dcfb63a0122bc9856f2435d404ada1b1cf"
    sha256 cellar: :any,                 arm64_linux:       "bf0586565204f5a7a9ce0dd554d885bd1f014a753594ccad5990ea9415ee95cd"
    sha256 cellar: :any,                 x86_64_linux:      "2e34ba1ead392c557e6664ba1b10d24dc47dfb346840ecc88550ff1608680bb3"
  end

  deny_network_access!

  def install
    system "make"
    bin.install "hyx"
  end

  test do
    require "pty"
    PTY.spawn(bin/"hyx", "test") do |r, w, pid|
      r.winsize = [80, 43]
      w.write "62726577:wq\n"
      r.read
    rescue Errno::EIO
      # GNU/Linux raises EIO when read is done on closed pty
    ensure
      r.close
      w.close
      Process.wait(pid)
    end
    assert_equal "brew", (testpath/"test").read
  end
end
