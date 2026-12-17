class Nave < Formula
  desc "Virtual environments for Node.js"
  homepage "https://github.com/isaacs/nave"
  url "https://github.com/isaacs/nave/archive/refs/tags/v3.6.0.tar.gz"
  sha256 "cc937df878455f4f96f6ebc3d2e7ba6c5488582dc33fdf99eed9523377d7952f"
  license "BlueOak-1.0.0"
  head "https://github.com/isaacs/nave.git", branch: "main"

  bottle do
    manifest_sha256 "887230be4e0491195af8d0d18b47897e9abd78afe4d42cbd2ab74375feb9226d"
    sha256 cellar: :any_skip_relocation, all: "7f476c7839cadc0d37a067e2fd4b5d2de7fccbba142e6aa8d9aeb92e984587c2"
  end

  allow_network_access! :test

  def install
    bin.install "nave.sh" => "nave"
  end

  test do
    assert_match "0.10.30", shell_output("#{bin}/nave ls-remote")
  end
end
