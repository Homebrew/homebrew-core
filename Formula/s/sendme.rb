class Sendme < Formula
  desc "Tool to send files and directories, based on iroh"
  homepage "https://iroh.computer/sendme"
  url "https://github.com/n0-computer/sendme/archive/refs/tags/v0.37.2.tar.gz"
  sha256 "f1ec240bf1849a148a379c1830daa5e9e2792b424516d001803fab7268821e63"
  license "MIT"
  head "https://github.com/n0-computer/sendme.git", branch: "main"

  bottle do
    manifest_sha256 "ab80edebe05d4b3517ce3e4c0a0182745c9a7b70e37425065a4c9fcf1e3ff5c7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "06ba58690c5047d6eb037665975d4a28a3c9ae67da396180b63b37bce18d861b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3959819877c68e52070707ba61f15f351b2fca173d2282241bdc20853e802e55"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1e877ee745a35bafeedaecc467da29b28de384d0f6d9ca210c44c560e0509656"
    sha256 cellar: :any,                 arm64_linux:       "d276a618f0b489defa157420c23a908284af5a8b92c528468a6cc8baefe6f186"
    sha256 cellar: :any,                 x86_64_linux:      "352f759d0723de8339702a9b3c014eb9e4d3c17456500cf6f870ed03931ee1c6"
  end

  depends_on "rust" => :build

  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/sendme --version")

    begin
      output_log = testpath/"output.log"
      pid = spawn bin/"sendme", "send", bin/"sendme", [:out, :err] => output_log.to_s
      sleep 4
      assert_match "imported file #{bin}/sendme", output_log.read
      assert_match "to get this data, use\nsendme receive", output_log.read
    ensure
      Process.kill("TERM", pid)
      Process.wait(pid)
    end
  end
end
