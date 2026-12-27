class Sdns < Formula
  desc "Privacy important, fast, recursive dns resolver server with dnssec support"
  homepage "https://sdns.dev/"
  url "https://github.com/semihalev/sdns/archive/refs/tags/v1.9.3.tar.gz"
  sha256 "c99a9e3287ca10b7c688d29b87a9009ebf6b58c307d948bf551673df4cc53839"
  license "MIT"
  head "https://github.com/semihalev/sdns.git", branch: "main"

  bottle do
    manifest_sha256 "70215ede216f22c6f60ad607b2414d597fb1bba35ad3ce482e3aaf1b6a0a0917"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "60f351f862d5e90c3c1f225050daa59ed593fe0ead058d9428dcf5c0343a12e0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1e09d30aae7cb4ea2a3759dec9f57b463bde299fe1f1c26386716ec27582979b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "24257eaa8e25ab9559dfb29bee644132fea581379582fe9d9a1decd68b27a175"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "99b57aae45243390fcd7cc253aa8cabc67b61a17d48b6fb591a38388347a5acc"
    sha256 cellar: :any,                 x86_64_linux:      "babc8d3a6b8a4381a2b6c87598af5d68f9eb74ba2a68f88300a385dbfb09d23d"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "make", "build"
    bin.install "sdns"
  end

  service do
    run [opt_bin/"sdns", "--config", etc/"sdns.conf"]
    keep_alive true
    require_root true
    error_log_path var/"log/sdns.log"
    log_path var/"log/sdns.log"
    working_dir opt_prefix
  end

  test do
    require "open3"
    stdout, = Open3.capture3(bin/"sdns", "--config", testpath/"sdns.conf", "--test")
    assert_match "Default config file generated", stdout
    assert_path_exists testpath/"sdns.conf"
  end
end
