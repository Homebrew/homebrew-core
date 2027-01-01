class Supermodel < Formula
  desc "Sega Model 3 arcade emulator"
  homepage "https://github.com/trzy/Supermodel"
  url "https://github.com/trzy/Supermodel/archive/refs/tags/v0.4-20261231-git-111a260.tar.gz"
  version "0.4-20261231-git-111a260"
  sha256 "3a26360692acfddc1f9487022b8c782e01461d5102a291ff10f3dfe3c9af9d2e"
  license "GPL-3.0-or-later"
  head "https://github.com/trzy/Supermodel.git", branch: "master"

  bottle do
    manifest_sha256 "def4eaffd927885bd913073c6a30aa0960848362e2164f733aca8461f7e1a8ec"
    sha256 cellar: :any, arm64_golden_gate: "00104550f35a3e281db7bbcfd002398bb175ef440a3c23c76b017582fd36eac9"
    sha256 cellar: :any, arm64_tahoe:       "9a8b2b34b5018cd82781b17546b4d18943b253cf4c979be7a9809391cc141a0d"
    sha256 cellar: :any, arm64_sequoia:     "08c1ceb6c03daec48af81608ca71fc7d33fea217bc098bce98d4d32f59708e83"
    sha256 cellar: :any, arm64_linux:       "6353047bcb679b116f882091c16f17048f56652f22afda143968fd8608744767"
    sha256 cellar: :any, x86_64_linux:      "535809c5abe36aa733ca6ca81ba9a1aafb2e6544ddead3cad870a94f56062b28"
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
