class Cimg < Formula
  desc "C++ toolkit for image processing"
  homepage "https://cimg.eu/"
  url "https://cimg.eu/files/CImg_4.1.0.zip"
  sha256 "ee536ae92be99cbc4b688e832fad83d3451fc94f632296b34323b7293ea8741a"
  license "CECILL-2.0"
  compatibility_version 1

  livecheck do
    url "https://cimg.eu/files/"
    regex(/href=.*?CImg[._-]v?(\d+(?:\.\d+)+)\.zip/i)
  end

  bottle do
    manifest_sha256 "e5214a05dc6d9c77f3c2169acfc24493dfed7455ea879e8946065f542702ca01"
    sha256 cellar: :any_skip_relocation, all: "8258a18825c6087e48761aed4fa09a73002c0f34a8a8ecfb3c2c900a1e252a09"
  end

  deny_network_access!

  def install
    include.install "CImg.h"
    prefix.install "Licence_CeCILL-C_V1-en.txt", "Licence_CeCILL_V2-en.txt"
    pkgshare.install "examples", "plugins"
  end

  test do
    ENV.append "CXX", "-std=c++17"
    cp_r pkgshare/"examples", testpath
    cp_r pkgshare/"plugins", testpath
    cp include/"CImg.h", testpath
    system "make", "-C", "examples", "image2ascii"
    system "examples/image2ascii"
  end
end
