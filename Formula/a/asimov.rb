class Asimov < Formula
  desc "Automatically exclude development dependencies from Time Machine backups"
  homepage "https://github.com/AsimovMac/asimov"
  url "https://github.com/AsimovMac/asimov/archive/refs/tags/v0.14.0.tar.gz"
  sha256 "05008ca37f561d7c51f1297f5357b8e9b2bd2b02eb9de6039ccb601031dffb5e"
  license "MIT"
  head "https://github.com/AsimovMac/asimov.git", branch: "main"

  bottle do
    manifest_sha256 "d3e1cf9deebe7e65395d9fbc92118369b0d320a194e7668ac4043603aa7b1e07"
    sha256 cellar: :any_skip_relocation, all: "5b9f23f6256cff2b8b06d9606c2741686ef10da95d63139cbe30d056ca1ffd5d"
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
