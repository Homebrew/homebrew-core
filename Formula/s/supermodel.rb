class Supermodel < Formula
  desc "Sega Model 3 arcade emulator"
  homepage "https://github.com/trzy/Supermodel"
  url "https://github.com/trzy/Supermodel/archive/refs/tags/v0.4-20261212-git-0e1bb67.tar.gz"
  version "0.4-20261212-git-0e1bb67"
  sha256 "719fddfa8c1cfa9a83c87eeb42a7c01a62d08d0e556c495baeb07f1aefef0fa3"
  license "GPL-3.0-or-later"
  head "https://github.com/trzy/Supermodel.git", branch: "master"

  bottle do
    manifest_sha256 "e5718aad82228698a531e4db09b9e929c4b1628c8977e4460f38e5c5b2e24219"
    sha256 cellar: :any, arm64_golden_gate: "cee1d4a3e0ffa8435e86a1a5c28fec51e3718e8c5021a100d1b87320a89a8a52"
    sha256 cellar: :any, arm64_tahoe:       "69263af79d8dfc768824ac8f29c46f6d21e6e7fc0f4c401551c1147b4a20b3f9"
    sha256 cellar: :any, arm64_sequoia:     "b3b7ad64408aced28a8d91e321612a24c95d854445c7bac0053589f1a91e8328"
    sha256 cellar: :any, arm64_linux:       "49c8abd949c9ac1ee88bf9f86b73bc4c01761b51c158309a31f4b71de42b9564"
    sha256 cellar: :any, x86_64_linux:      "b55ddfb508fb828744050198e19346c4bd4edb7d7c953c5e305b8a6d50568513"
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
