class Nave < Formula
  desc "Virtual environments for Node.js"
  homepage "https://github.com/isaacs/nave"
  url "https://github.com/isaacs/nave/archive/refs/tags/v3.6.0.tar.gz"
  sha256 "cc937df878455f4f96f6ebc3d2e7ba6c5488582dc33fdf99eed9523377d7952f"
  license "BlueOak-1.0.0"
  head "https://github.com/isaacs/nave.git", branch: "main"

  bottle do
    manifest_sha256 "24ad00199d97eaa9b0b598509c47270433ff1021c141e6b2f8352d5265d0ce64"
    sha256 cellar: :any_skip_relocation, all: "679e77c8d665fdb026693a925c60334261d01ddd1657bb2ece40ccf36d0f5eb1"
  end

  allow_network_access! :test

  def install
    bin.install "nave.sh" => "nave"
  end

  test do
    assert_match "0.10.30", shell_output("#{bin}/nave ls-remote")
  end
end
