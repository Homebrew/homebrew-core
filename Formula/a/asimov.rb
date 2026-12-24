class Asimov < Formula
  desc "Automatically exclude development dependencies from Time Machine backups"
  homepage "https://github.com/AsimovMac/asimov"
  url "https://github.com/AsimovMac/asimov/archive/refs/tags/v0.14.0.tar.gz"
  sha256 "05008ca37f561d7c51f1297f5357b8e9b2bd2b02eb9de6039ccb601031dffb5e"
  license "MIT"
  head "https://github.com/AsimovMac/asimov.git", branch: "main"

  bottle do
    manifest_sha256 "9f32eb11acc16ef4cdfa488463fa94d60e50fe8b2ef209303c351a83437a3aca"
    sha256 cellar: :any_skip_relocation, all: "812b3fd5cf180d98fa90628c14d32a5d835fe3e234c29d8f09bf17c5cff99e5d"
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
