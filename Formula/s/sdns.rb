class Sdns < Formula
  desc "Privacy important, fast, recursive dns resolver server with dnssec support"
  homepage "https://sdns.dev/"
  url "https://github.com/semihalev/sdns/archive/refs/tags/v1.9.2.tar.gz"
  sha256 "12e04c7d8e7e7511e3f89a33df32687cff1d33d39f9065244fe78a3f08b7032c"
  license "MIT"
  head "https://github.com/semihalev/sdns.git", branch: "main"

  bottle do
    manifest_sha256 "17d087a39e503a3689e162979056c26bf869b9f5cf8cd44ded83a02ef725d880"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3b199faeb4979cbfd3e635719cbf0cdb2cc777d4a84fad212797621b41a2a157"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9745ea56bd53e1f97e20d86dbaedd71bb0c5cfed3f2ea9d1e974203438b0591a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "530505d885f60b9dfd0b6a913c6efd415e6e76d3e7e00e0d9a9af85ba6cfe2cf"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6580b8261aadb80074267fbb8b6123e5fc7ced52b5eb8d32ce5e02c0a1a9dce2"
    sha256 cellar: :any,                 x86_64_linux:      "d303c0a7f6d11c7b51702d1cdad4593ee6c29b911fc75961560e2ae44c105303"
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
