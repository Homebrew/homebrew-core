class Supermodel < Formula
  desc "Sega Model 3 arcade emulator"
  homepage "https://github.com/trzy/Supermodel"
  url "https://github.com/trzy/Supermodel/archive/refs/tags/v0.4-20261230-git-62e9a3a.tar.gz"
  version "0.4-20261230-git-62e9a3a"
  sha256 "76162c38bbefd1492b192a5618d241bc6b835426ee08cbeb402da9e95224fb57"
  license "GPL-3.0-or-later"
  head "https://github.com/trzy/Supermodel.git", branch: "master"

  bottle do
    manifest_sha256 "edae56a9a0be1691f2013e9ab8c296682743310dc2f1b17df02665278291ed5e"
    sha256 cellar: :any, arm64_golden_gate: "c0a3f3a2ea57c408266a6ae42d29c0b0a1cf088e12d1a87e3a01f263e5de8204"
    sha256 cellar: :any, arm64_tahoe:       "e92e850b7503855db83834db16291ee3fc8e59d6292f222a3dec517edfbc86a0"
    sha256 cellar: :any, arm64_sequoia:     "252300a05816f573a6b8ed7dd82d45d3edfd94f7f947ffe4df1b044724f51dbe"
    sha256 cellar: :any, arm64_linux:       "f93988df64dee30b6f38d65954cf3e4639e38eff61a087ed1264d3c886994a92"
    sha256 cellar: :any, x86_64_linux:      "fd69db391a7b4ec9f18b9bfca3c35354639e506657b491a48316de167ebc5849"
  end

  depends_on "sdl2-compat"
  depends_on "sdl2_net"

  on_linux do
    depends_on "libglvnd"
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
