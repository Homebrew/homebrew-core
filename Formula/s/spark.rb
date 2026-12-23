class Spark < Formula
  desc "Sparklines for the shell"
  homepage "https://zachholman.com/spark/"
  url "https://github.com/holman/spark/archive/refs/tags/v1.0.2.tar.gz"
  sha256 "d82aaa9eabe5f04cb87b08ed3116b56a8ab6f0394ca28fdb02f5165639a39cb8"
  license "MIT"

  bottle do
    rebuild 1
    manifest_sha256 "8a9c69fe4cdbbf9b2409a93b985f5c0bdc0086787c13069f5a7f2f2f91921734"
    sha256 cellar: :any_skip_relocation, all: "538b171dbbf8740d4bd1ead547ed1928f3fc03d6846fd9ab1cc4a6c37707d09c"
  end

  deny_network_access!

  def install
    bin.install "spark"
  end

  test do
    system bin/"spark"
  end
end
