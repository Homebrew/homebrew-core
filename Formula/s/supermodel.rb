class Supermodel < Formula
  desc "Sega Model 3 arcade emulator"
  homepage "https://github.com/trzy/Supermodel"
  url "https://github.com/trzy/Supermodel/archive/refs/tags/v0.4-20261212-git-0e1bb67.tar.gz"
  version "0.4-20261212-git-0e1bb67"
  sha256 "719fddfa8c1cfa9a83c87eeb42a7c01a62d08d0e556c495baeb07f1aefef0fa3"
  license "GPL-3.0-or-later"
  head "https://github.com/trzy/Supermodel.git", branch: "master"

  bottle do
    manifest_sha256 "094cbc50e0e9798ebc22187a9ee22c67f8f7f94766a833a0b6a40ed0ead85f38"
    sha256 cellar: :any, arm64_golden_gate: "7ac7b69876ec28a914b79301ba3ff4a523e74475fc5657a8427f34c39d024973"
    sha256 cellar: :any, arm64_tahoe:       "de6ae6a96705be7c09dc2d02a292d6fa931885383336a44c76e1e3d4cebbea10"
    sha256 cellar: :any, arm64_sequoia:     "17a62048d4c86ca6e872ae830734c7ca4bdcd676130198220fc53e6852f29b50"
    sha256 cellar: :any, arm64_linux:       "dfc42ae800543f9b41b9581551681cafcaa4e07c17b315f3643a5ea5c48b07ea"
    sha256 cellar: :any, x86_64_linux:      "fa8dbb464ea7f7df3d969c6c755407f8128beb1dd25ca0ce6af2a8e24dbe9d5e"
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
