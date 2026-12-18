class Supermodel < Formula
  desc "Sega Model 3 arcade emulator"
  homepage "https://github.com/trzy/Supermodel"
  url "https://github.com/trzy/Supermodel/archive/refs/tags/v0.4-20261218-git-1e71a77.tar.gz"
  version "0.4-20261218-git-1e71a77"
  sha256 "8f13cbb9c95dc3c79e4b8abc5d99f2e3d5b92d7c85be3fe887bdfb1172a4dc8a"
  license "GPL-3.0-or-later"
  head "https://github.com/trzy/Supermodel.git", branch: "master"

  bottle do
    manifest_sha256 "51c519fca6f304b2ffd498a318c63cdc415bcf0395f955b2aa0fe659d964a793"
    sha256 cellar: :any, arm64_golden_gate: "08f89f36bdf6280f93c2878df3703a17ce58f7be44656407254f62fb082b704c"
    sha256 cellar: :any, arm64_tahoe:       "6d7da33ce46c7a9fa1ab3203296fdf7ff7ab30a4efef9be043d8805ce50359eb"
    sha256 cellar: :any, arm64_sequoia:     "3d644f0d6aaf009d343001226f8dcbdc0e32ab7f57bb98bbfb774239f99d4f16"
    sha256 cellar: :any, arm64_linux:       "4885272623dd61b7086463ebb2d53bef8b6a3c3addcb689989ebe0613daaa11b"
    sha256 cellar: :any, x86_64_linux:      "feca62c4bd9b3e6fffee665e5d77305292e07cb3bf92d97a5b3843d59aad28d6"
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
    assert_match "No games defined", shell_output("#{bin}/supermodel -list-games")
  end
end
