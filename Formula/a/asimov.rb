class Asimov < Formula
  desc "Automatically exclude development dependencies from Time Machine backups"
  homepage "https://github.com/AsimovMac/asimov"
  url "https://github.com/AsimovMac/asimov/archive/refs/tags/v0.14.1.tar.gz"
  sha256 "de84848d2d7b0eb30c16b6230dca691de3f08303b08fa9ccf5360a131af14b5a"
  license "MIT"
  head "https://github.com/AsimovMac/asimov.git", branch: "main"

  bottle do
    manifest_sha256 "4eba192a5369dcef09f29c06bc82063660e7d5a9c3dfeb641e1297f5289be802"
    sha256 cellar: :any_skip_relocation, all: "5a0fb351647d887eb6af647416d98bc8600e8ed5c21bda2f4dbda3ec4f20cb2d"
  end

  deny_network_access!

  def install
    bin.install "bin/asimov"
    libexec.install "lib/asimov"
    pkgshare.install Dir["data/*"]
  end

  # Asimov will run in the background on a daily basis
  service do
    run opt_bin/"asimov"
    run_type :interval
    interval 86400 # 24 hours = 60 * 60 * 24
  end

  test do
    assert_match "No new directories to exclude", shell_output(bin/"asimov")
  end
end
