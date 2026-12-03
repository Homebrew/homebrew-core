class Supermodel < Formula
  desc "Sega Model 3 arcade emulator"
  homepage "https://github.com/trzy/Supermodel"
  url "https://github.com/trzy/Supermodel/archive/refs/tags/v0.4-20261203-git-a1a721d.tar.gz"
  version "0.4-20261203-git-a1a721d"
  sha256 "f699a38e6861d51d86fa4d38c3cfc421b4b3fd9836b20161d22a04a647908d26"
  license "GPL-3.0-or-later"
  head "https://github.com/trzy/Supermodel.git", branch: "master"

  bottle do
    manifest_sha256 "56b6684bdcb18367643c1af45e2f2f45e0fd9dca7b6e2095c148db370776a54e"
    sha256 cellar: :any, arm64_golden_gate: "1a0c0130578ec1e7fb32e61881a43d0500785a45019ed42cb1acb8ee36dc603c"
    sha256 cellar: :any, arm64_tahoe:       "3041983ca088e0f4cc502115b5796e8c2208372f9722953382f73c669e61a0a8"
    sha256 cellar: :any, arm64_sequoia:     "24af62df239e6d1ce6f3977408dd6da67cb9e53057df09c2deed4142b32d28d8"
    sha256 cellar: :any, arm64_linux:       "8aab169659b4705578ed90706375a88351237c748b9d6e39e21792708104b7b1"
    sha256 cellar: :any, x86_64_linux:      "489f218e53f4740588a741bd5ead0ee3bce16534124d5c3c996cee15785ea0b1"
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
