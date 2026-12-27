class Spark < Formula
  desc "Sparklines for the shell"
  homepage "https://zachholman.com/spark/"
  url "https://github.com/holman/spark/archive/refs/tags/v1.0.2.tar.gz"
  sha256 "d82aaa9eabe5f04cb87b08ed3116b56a8ab6f0394ca28fdb02f5165639a39cb8"
  license "MIT"

  bottle do
    manifest_sha256 "423a878627b8290f69b37bfdf6b11d2d1dad26c4a23d2035e13028512c03916d"
    sha256 cellar: :any_skip_relocation, all: "8aec63d76d10df94a37c721743cb97060bb5fea40bfa0149f36961565241bfa0"
  end

  deny_network_access!

  def install
    bin.install "spark"
  end

  test do
    system bin/"spark"
  end
end
