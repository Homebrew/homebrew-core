class Supermodel < Formula
  desc "Sega Model 3 arcade emulator"
  homepage "https://github.com/trzy/Supermodel"
  url "https://github.com/trzy/Supermodel/archive/refs/tags/v0.4-20261204-git-7c490b3.tar.gz"
  version "0.4-20261204-git-7c490b3"
  sha256 "dc2fb73074cf81c3bd303bb0fd980a4a3a76394a61eb9c893c84eb36c5c5f33d"
  license "GPL-3.0-or-later"
  head "https://github.com/trzy/Supermodel.git", branch: "master"

  bottle do
    manifest_sha256 "138990810d10780a89b6a25264943b9eead866bd07bfe6af6ab9141b6749e5d2"
    sha256 cellar: :any, arm64_golden_gate: "7369158c118bbd25dafc30c993a41f7e689743351e5fe22b269d9663f31fc3a7"
    sha256 cellar: :any, arm64_tahoe:       "d481820f6b0d93ac2dd03e1a41b04c8c4590a1207459a5f0065712ba35fdb8bd"
    sha256 cellar: :any, arm64_sequoia:     "c6a44adcc6e63152991be9501c900cb3d633a6172f547be126952c5e64ae54b0"
    sha256 cellar: :any, arm64_linux:       "14f2664ca7ccba080442d0c0836f2e5b035db4f2c3af8d6c3816ec38d5793aac"
    sha256 cellar: :any, x86_64_linux:      "cef72e9fb1cc443b03e158dead844675698cdfec655db13619fa138a87cc6783"
  end

  depends_on "sdl2-compat"
  depends_on "sdl2_net"

  on_linux do
    depends_on "mesa"
    depends_on "mesa-glu"
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    # Not using Makefile.OSX as it uses prebuilt frameworks
    system "make", "-f", "Makefiles/Makefile.UNIX", "BIN_DIR=#{bin}"
  end

  test do
    system bin/"supermodel", "-print-games"
  end
end
