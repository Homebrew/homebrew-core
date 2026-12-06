class Supermodel < Formula
  desc "Sega Model 3 arcade emulator"
  homepage "https://github.com/trzy/Supermodel"
  url "https://github.com/trzy/Supermodel/archive/refs/tags/v0.4-20261206-git-0bb5b8f.tar.gz"
  version "0.4-20261206-git-0bb5b8f"
  sha256 "c26c9a2389f2bc9fb24078c68d229c7ab427d3d2ed68b58219931cfa7236d263"
  license "GPL-3.0-or-later"
  head "https://github.com/trzy/Supermodel.git", branch: "master"

  bottle do
    manifest_sha256 "1bca9d4781d935c95f944b58c9d20a5227e4ca52835cc20ce580dcaacd4e9766"
    sha256 cellar: :any, arm64_golden_gate: "a5d8a0205c73e1cd8a8a9f70f35790f690a0a39d13e6392ce224881fe944de27"
    sha256 cellar: :any, arm64_tahoe:       "548a697a930deeac506e9ca75c2e0848897a6f07d7c61e0965acc11a1f5aa1f8"
    sha256 cellar: :any, arm64_sequoia:     "0c8e3278dc5801a5b1e6afd4aa567a53248006f74c0d5e6e4afa1b60bd6ef591"
    sha256 cellar: :any, arm64_linux:       "727f1f55648f0ef3d59b07546d03a3763520694ecc07dacc024a49840547bbea"
    sha256 cellar: :any, x86_64_linux:      "73f0a999d3ab3f08882238e7ff2e68448256007c66b9784d6730aaf943f6f7c7"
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
