class Serie < Formula
  desc "Rich git commit graph in your terminal"
  homepage "https://lusingander.github.io/serie/"
  url "https://github.com/lusingander/serie/archive/refs/tags/v0.11.3.tar.gz"
  sha256 "4ec71c5f97cc0b40ec93fca9f9ec16d4a19dc9a8bb8211abf27ccbb9fdf5554f"
  license "MIT"
  head "https://github.com/lusingander/serie.git", branch: "master"

  bottle do
    manifest_sha256 "7fa46da65d40eb5853f84ee4b14135c3a8f982d725c64d6d1ff33f4e832749a7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "23871508b28d09c8dadc012a620a0dbee12719042758c3b184779cae6a62010c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "636e6d9a5ed767bcb13618995cbb3d56835f05d8f5b9acc8a14adcb8a5756bca"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ad8bc17d31ad3921222e9fbec082505fb0524d81cfb7fa61dab8b77e240f14e2"
    sha256 cellar: :any,                 arm64_linux:       "9ccde156b5108dfb2ccc57c7c92c87b0a668a2bd8bdac79300565cfc7bbf0230"
    sha256 cellar: :any,                 x86_64_linux:      "82cddd2a5cf766b507e759224511c2e0377118da94b208e144cc2f74d503ad6b"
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
    assert_match version.to_s, shell_output("#{bin}/serie --version")

    system "git", "init"
    system "git", "commit", "--allow-empty", "-m", "Initial commit"

    begin
      output_log = testpath/"output.log"
      if OS.mac?
        pid = spawn bin/"serie", [:out, :err] => output_log.to_s
      else
        require "pty"
        r, _w, pid = PTY.spawn("#{bin}/serie > #{output_log}")
        r.winsize = [80, 130]
      end
      sleep 1
      assert_match "Initial commit", output_log.read
    ensure
      Process.kill("TERM", pid)
      Process.wait(pid)
    end
  end
end
