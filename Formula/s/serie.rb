class Serie < Formula
  desc "Rich git commit graph in your terminal"
  homepage "https://lusingander.github.io/serie/"
  url "https://github.com/lusingander/serie/archive/refs/tags/v0.11.1.tar.gz"
  sha256 "70f469e3c4264c88294a94516cadbc7dfe644de4eec76263965904da7d6b4b8e"
  license "MIT"
  head "https://github.com/lusingander/serie.git", branch: "master"

  bottle do
    manifest_sha256 "a1aaa901d4f41027434ad60b20c6aeeddde87217a25dbd5881c7693316609285"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e5c0db491695e530f4809d0d34b193438cafc0b7302f137ffe9269c5b8754e74"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4c053e2aec7723b0ec135f377b865b938bd691744a17728a6ed6991928f8eeb6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e348ba596e607be52ccfda3cb5cf696e799e01daeb9c14da59794d5033bf38b0"
    sha256 cellar: :any,                 arm64_linux:       "61d17464f73f5e11ce9dce63d621cddf08e207d978f04a31cb5e09000644d761"
    sha256 cellar: :any,                 x86_64_linux:      "41dece9ac20eb16fbfa62cecf38dfe6930daeb3cff9318d0eff7e389965e72f1"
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
