class Serie < Formula
  desc "Rich git commit graph in your terminal"
  homepage "https://lusingander.github.io/serie/"
  url "https://github.com/lusingander/serie/archive/refs/tags/v0.11.2.tar.gz"
  sha256 "fe5362c519ce53749053790e049e3776a999bd3407433648483e38db22359b93"
  license "MIT"
  head "https://github.com/lusingander/serie.git", branch: "master"

  bottle do
    manifest_sha256 "d6e3ba7e33825d63cfdea637942629c662757672f15b7988788a9e87345340e0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "53ea761f3e268e40c7a83acde6641b58c8f5e52700acad404ef0b976a8250ff1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d98d51d477a3e3618e3fe141327fbafb59ff518c3934983b5bf569b7b7dceb34"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e3a9f07bab832aa4b70f685c26f5b08710f7ff68c7bea959f82d7d9ebc5a35bd"
    sha256 cellar: :any,                 arm64_linux:       "2c48721dd5287eb99d9ddd5ec476ddc935c05cd1d95b080706e3190cdb9c28f6"
    sha256 cellar: :any,                 x86_64_linux:      "515de7ca43a431ec057a81b7a1c2f544f0dcb19ef494001f059ba0e9bde6a941"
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
