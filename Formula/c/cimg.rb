class Cimg < Formula
  desc "C++ toolkit for image processing"
  homepage "https://cimg.eu/"
  url "https://cimg.eu/files/CImg_4.1.2.zip"
  sha256 "1563349cb435e555d953d27fbfdef6bc859e770c988c6f8e743b68c672c1f5db"
  license "CECILL-2.0"
  compatibility_version 1

  livecheck do
    url "https://cimg.eu/files/"
    regex(/href=.*?CImg[._-]v?(\d+(?:\.\d+)+)\.zip/i)
  end

  bottle do
    manifest_sha256 "758b21a6c4508fbc99e7bd272b69336185b96d5550e60e76b8be640ae2982930"
    sha256 cellar: :any_skip_relocation, all: "ac44e80fcd25d36b2374c1d6290bc2151d87cff92ad390ea786b6251eff6bed1"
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
