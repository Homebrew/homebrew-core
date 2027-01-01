class Supermodel < Formula
  desc "Sega Model 3 arcade emulator"
  homepage "https://github.com/trzy/Supermodel"
  url "https://github.com/trzy/Supermodel/archive/refs/tags/v0.4-20270101-git-330cdcc.tar.gz"
  version "0.4-20270101-git-330cdcc"
  sha256 "db05ffaed101bf37a13f0de028b18a2713e6b8c13cf30ed13220519b4b79056f"
  license "GPL-3.0-or-later"
  head "https://github.com/trzy/Supermodel.git", branch: "master"

  bottle do
    manifest_sha256 "3df4af881d558cdb6a7002aac9ed5bd75a4ceafc92b321b5965f51c139ad0cdb"
    sha256 cellar: :any, arm64_golden_gate: "7f047c6ae197416d735c21ad6caf8b31071344ae2159e7a8b499a047a592428f"
    sha256 cellar: :any, arm64_tahoe:       "efb38bda8dd8deb704e5aa4b5a01441a501163f1f725d6b799248d002f071f45"
    sha256 cellar: :any, arm64_sequoia:     "91b5cce47ae53b6748ca6428a5e994c555d403f40c73f2d542519cbd7295f7b5"
    sha256 cellar: :any, arm64_linux:       "ad087548e09f8526e270db1d64b62806add70c921b871927111ba1edf9c2b199"
    sha256 cellar: :any, x86_64_linux:      "14b92697e87e639fb113d4e29b620861e5d07c5c288c138c2f98479578f93596"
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
