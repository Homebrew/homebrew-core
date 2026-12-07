class Supermodel < Formula
  desc "Sega Model 3 arcade emulator"
  homepage "https://github.com/trzy/Supermodel"
  url "https://github.com/trzy/Supermodel/archive/refs/tags/v0.4-20261207-git-69d6d73.tar.gz"
  version "0.4-20261207-git-69d6d73"
  sha256 "1c85d8398271f46c7806dc3b13f291b0e783f5c8863b0276b408f0d240fb9565"
  license "GPL-3.0-or-later"
  head "https://github.com/trzy/Supermodel.git", branch: "master"

  bottle do
    manifest_sha256 "130fef0a6f8a41ffdca291fdc49abc10c30a21570c8609b1197afc0cbc58dca5"
    sha256 cellar: :any, arm64_golden_gate: "3ae9192c7b6cb9b3fadb0c026526b9f42816a580841fd99ac3b6988c15fe7796"
    sha256 cellar: :any, arm64_tahoe:       "74e2d70b1c4403f797da7ca7fd846363b0f98a832fff905dea1f9941f3852e46"
    sha256 cellar: :any, arm64_sequoia:     "02a613c9d83df6d0f0a7626091ef0cb6074909f7789b1435de827d790737e68b"
    sha256 cellar: :any, arm64_linux:       "721f8ab5e19e383172dd15bbc9fcefd1f8a6ab5eb39616204a174700bb84930d"
    sha256 cellar: :any, x86_64_linux:      "a0fc04dd4328efaaa6f012bffcea040026458e37b29336241440648243b7a2f2"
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
