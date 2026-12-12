class Threatdeck < Formula
  desc "TUI threat intelligence monitoring and alerting platform"
  homepage "https://threatdeck.io/"
  url "https://github.com/gripebomb/ThreatDeck/archive/refs/tags/v0.7.0.tar.gz"
  sha256 "545987f1c2d73255b75c66ba0d4416997ca650d322c8e466b23363df5bc119d7"
  license "MIT"
  head "https://github.com/gripebomb/ThreatDeck.git", branch: "main"

  bottle do
    manifest_sha256 "4d15c2a00acfb0532006eb4147d9baaff295b6a02a6a61adeb2431ca408437c4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4080cac93c477c5c8c911474d349f41d1af04938611561cf106942e1e83933f8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "328350dd54bee45fe7653b29eb89087f2405ad94dbd581d9d4923d5c088e5886"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c5d3471874a8c65f03c0ff5d095005ce38af72c22422f03741048767dd2f5870"
    sha256 cellar: :any,                 arm64_linux:       "1c4f5a30bf55411a925543f4aec499c6a889221cddf72c9d13388ff4bb457fa0"
    sha256 cellar: :any,                 x86_64_linux:      "3eda1faa445586c7a3519b2ab57538f9f3c9744db2857bbc145ed153acf26d68"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "openssl@4"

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
