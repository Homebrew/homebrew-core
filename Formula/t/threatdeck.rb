class Threatdeck < Formula
  desc "TUI threat intelligence monitoring and alerting platform"
  homepage "https://threatdeck.io/"
  url "https://github.com/gripebomb/ThreatDeck/archive/refs/tags/v0.7.0.tar.gz"
  sha256 "545987f1c2d73255b75c66ba0d4416997ca650d322c8e466b23363df5bc119d7"
  license "MIT"
  head "https://github.com/gripebomb/ThreatDeck.git", branch: "main"

  bottle do
    manifest_sha256 "93bc4df8ed5b29dffc8543f9712ef352b00c2ab9b13c9eac90d540d7c6b7e206"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "487bc71fd7b5414d52a25bfd2d060672863b81def217bb35aa6afb48e08ddfac"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "84c0e0a9769abe8b0425ef49da7884a04bb4ab69c8f3c32c15ec258d7bd3138c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cfe9c299b43d0185f0461ef779962c088e0814d0cb17bd646b3ca9b374f943c9"
    sha256 cellar: :any,                 arm64_linux:       "3bad62cd759923acd8ffed6f1b85bc4189811b4e89c3cad7f9257ad272a77396"
    sha256 cellar: :any,                 x86_64_linux:      "dabd674d7902f0ea2d36b2b15220fd1a9a8dfb2370b9bf9618e79ba8651d1788"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "openssl@4" # Uses Secure Transport on macOS
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    input, _, wait_thr = Open3.popen2 "script -q screenlog.ansi"
    input.puts "stty rows 80 cols 130"
    input.puts "env LC_CTYPE=en_US.UTF-8 LANG=en_US.UTF-8 TERM=xterm #{bin}/ThreatDeck"
    sleep 2
    # select settings tab
    input.puts "0"
    sleep 2
    input.puts "q"
    sleep 2
    input.close

    # The captured TUI screen contains invalid UTF-8 bytes, which would make
    # assert_match raise; scrub them before matching.
    screenlog = (testpath/"screenlog.ansi").read.scrub
    assert_match "Alert retention", screenlog
  ensure
    Process.kill("TERM", wait_thr.pid)
  end
end
