class OneMl < Formula
  desc "Reboot of ML, unifying its core and (now first-class) module layers"
  homepage "https://people.mpi-sws.org/~rossberg/1ml/"
  url "https://people.mpi-sws.org/~rossberg/1ml/1ml-0.1.zip"
  sha256 "64c40c497f48355811fc198a2f515d46c1bb5031957b87f6a297822b07bb9c9a"
  license "Apache-2.0"
  revision 2

  livecheck do
    url :homepage
    regex(/href=.*?1ml[._-]v?(\d+(?:\.\d+)+)\.zip/i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "14bc04f3634a2a15a09a1a476e6d979d236d5d89d8f3cd01f2d0126f7c075967"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1a570301935a2ad0c76d2833a49391059ea6e3ff399764863dc5fef027959874"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "860fb358a7e0ec0e442bef49e7b48935e44f016a46a24d45d488f96944d16f7e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "518403a9c2d724be15ba74440476759174fa0f95e7e5e18d799df42dc406d0f1"
    sha256 cellar: :any_skip_relocation, arm64_sonoma:      "207e335ea41c537930e2683266f8995d50faa3619d9ae8ed5de3b671aafcbfdb"
    sha256 cellar: :any_skip_relocation, arm64_ventura:     "64459d8c45af5876e383b215b4e717ae48d897a33c0dd456bf8ba33cb383a4a8"
    sha256 cellar: :any_skip_relocation, arm64_monterey:    "368f5935a15438e05e77d4293c36e2922b552b890e16819848de0c0d67a63856"
    sha256 cellar: :any_skip_relocation, arm64_big_sur:     "f160c6c8c3c5f2bdaa67f5b6a478718d622defd245d2c2cc292f3bb9eb7c9de1"
    sha256 cellar: :any_skip_relocation, sonoma:            "27b7971ea9c937351fb074cd81ca3f3434aa1f3816e90a54399fbbd2ffb3484a"
    sha256 cellar: :any_skip_relocation, ventura:           "ca2bfa6656aa76e091ffa4b6b8cf56701931658911e2d84f010d6b98860ad6b3"
    sha256 cellar: :any_skip_relocation, monterey:          "e7bfeee525cb93ea0115f8d68e3f2efb1392394bf0811869d1db7f54bc9bd783"
    sha256 cellar: :any_skip_relocation, big_sur:           "bc39abea38a72c696d33bc62d13f21c2ed32cd45ee8a6ab66f78d2a9b654961e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ec02fcb0d5d571addf9834569a211f12339d0ac9bfda48b71885214f737d0d10"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "924420564fa34eddc5c750e2d12b0cddb9326d7d2001eeeebfd70d6ca32ad63f"
  end

  depends_on "ocaml" => :build

  # OCaml 4.06 and later compatibility
  patch do
    url "https://github.com/rossberg/1ml/commit/f99c0b3497c1f18c950dfb2ae3989573f90eaafd.patch?full_index=1"
    sha256 "778c9635f170a29fa6a53358e65fe85f32320eb678683ddd23e0e2c6139e7a6e"
    type :backport
  end

  deny_network_access!

  def install
    system "make"
    bin.install "1ml"
    (pkgshare/"stdlib").install Dir.glob("*.1ml")
    doc.install "README.txt"
  end

  test do
    system bin/"1ml", pkgshare/"stdlib/prelude.1ml", pkgshare/"stdlib/paper.1ml"
  end
end
