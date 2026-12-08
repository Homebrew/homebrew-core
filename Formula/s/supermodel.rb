class Supermodel < Formula
  desc "Sega Model 3 arcade emulator"
  homepage "https://github.com/trzy/Supermodel"
  url "https://github.com/trzy/Supermodel/archive/refs/tags/v0.4-20261208-git-819a982.tar.gz"
  version "0.4-20261208-git-819a982"
  sha256 "6ddfcd91ae892c47884bf3f565207ae55327044b3d242878355723db62396ae6"
  license "GPL-3.0-or-later"
  head "https://github.com/trzy/Supermodel.git", branch: "master"

  bottle do
    manifest_sha256 "f2e78da837e2b315a4f0397de586de7368457aab36c20dc86a898b5954474b26"
    sha256 cellar: :any, arm64_golden_gate: "059144b5b65d7bfe86034cb7dbfc16438606e5220a9f6f4c0d18ce5f96287dd0"
    sha256 cellar: :any, arm64_tahoe:       "2e790b232f264a47d83b56373601d61ca32fe57480c0ed285ed69162f6f156ab"
    sha256 cellar: :any, arm64_sequoia:     "921f18a866e5810d05e46779882ca233f6c7b008ca47834dbaf01dd0e623c315"
    sha256 cellar: :any, arm64_linux:       "f90a2b0693b0259aaf4c9fb88d7d5a46bc81e18541c7f34cf0af62305802a69d"
    sha256 cellar: :any, x86_64_linux:      "b8fb1884ae4acc5e253cc75ff6c7ba64eb00a6f0d42678e6f985bb2c2d5ef430"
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
