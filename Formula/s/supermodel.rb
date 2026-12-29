class Supermodel < Formula
  desc "Sega Model 3 arcade emulator"
  homepage "https://github.com/trzy/Supermodel"
  url "https://github.com/trzy/Supermodel/archive/refs/tags/v0.4-20261227-git-3593b9f.tar.gz"
  version "0.4-20261227-git-3593b9f"
  sha256 "a19f3527c5184b127467cfbf41e0502aec0650ad8619ac334477b3e235e05aca"
  license "GPL-3.0-or-later"
  head "https://github.com/trzy/Supermodel.git", branch: "master"

  bottle do
    rebuild 1
    manifest_sha256 "f55ae8a1bd0258dfd9a619c780891550c1485fba8b7e27c84119ed49b438715f"
    sha256 cellar: :any, arm64_golden_gate: "114dbcb6f13e53c5ad8e5056f4de0327aacf75c97a9d4a5895c3504da5394a38"
    sha256 cellar: :any, arm64_tahoe:       "9b20d362d720a8899da9e925b5ab86d762b8f7f3ba4ff31bb27d9e8a275ecdd0"
    sha256 cellar: :any, arm64_sequoia:     "63bf3fbdd0fd138dc0dcaa46ece8a246c75e8f3aafe02700e7e48aa6de831a36"
    sha256 cellar: :any, arm64_linux:       "5653d3fb7c5dcbdc36f3bb084bb165fedfa189822f01071e92b2302af2a17f26"
    sha256 cellar: :any, x86_64_linux:      "f1cfe570976fbffa2edcb86efc31074fbf9943f733a973753d93db7eae2b4756"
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
