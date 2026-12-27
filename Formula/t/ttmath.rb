class Ttmath < Formula
  desc "Bignum library for C++"
  homepage "https://www.ttmath.org/"
  url "https://downloads.sourceforge.net/project/ttmath/ttmath/ttmath-0.9.3/ttmath-0.9.3-src.tar.gz"
  sha256 "4a9a7d1d377fc3907fb75facd4817ba6ac9d60bb4837584256467a54705c6fde"
  license "BSD-3-Clause"
  compatibility_version 1

  bottle do
    rebuild 1
    manifest_sha256 "c53ab5bdbfc4c0d7251753727a8824326a1562a64dc742008e48232e7c550026"
    sha256 cellar: :any_skip_relocation, all: "3f53ff4798c67c56be591df93ec2ee2d2d5609ee894d958528ebd2cb65a75ccc"
  end

  deny_network_access!

  def install
    include.install "ttmath"
    pkgshare.install "samples"
  end

  test do
    cp_r pkgshare/"samples", testpath
    system "make", "-C", "samples", "all"
  end
end
