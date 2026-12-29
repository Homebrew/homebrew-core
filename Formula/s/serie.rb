class Serie < Formula
  desc "Rich git commit graph in your terminal"
  homepage "https://lusingander.github.io/serie/"
  url "https://github.com/lusingander/serie/archive/refs/tags/v0.11.4.tar.gz"
  sha256 "5411342058271c4e432d06289b5ef2d1772cc7e8882fc3d90033a34212567fd8"
  license "MIT"
  head "https://github.com/lusingander/serie.git", branch: "master"

  bottle do
    manifest_sha256 "73b8f1a5ba8d0759c9380862106d97bd48748ac7c8464c2177ae20b323c72f2a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "64c763f8387b7e62363df563e14ba08cc27e14fd058cc3fdbf31950aee8df739"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "537d49d0fd8d3b16dab46b502173d94347bf806d5febf11ed8dc69dcb5538780"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7be324482cf9b6d20b1601af916574e1dfe0e48e0d0d9e737ace4a3fd5c69031"
    sha256 cellar: :any,                 arm64_linux:       "1b74d6d48eaff4d27d113476dd432c6d2ec07efe615d5164c755b3616a937ffc"
    sha256 cellar: :any,                 x86_64_linux:      "3bfbb0decf6d3bea6e7af54154802595241999b356f7685a0e92cd76c2174206"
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
