class Supermodel < Formula
  desc "Sega Model 3 arcade emulator"
  homepage "https://github.com/trzy/Supermodel"
  url "https://github.com/trzy/Supermodel/archive/refs/tags/v0.4-20261229-git-7fec644.tar.gz"
  version "0.4-20261229-git-7fec644"
  sha256 "944bfd3d051095a2bb38225eb6e264729b18caa83fe6eef841a74f36edf9c45d"
  license "GPL-3.0-or-later"
  head "https://github.com/trzy/Supermodel.git", branch: "master"

  bottle do
    manifest_sha256 "15161d4bcf099a7e3d1226676826f59163767bef51cf0b2f3084eac8f3a592dc"
    sha256 cellar: :any, arm64_golden_gate: "f79eb189dbc9c694a9be99cdc59d24540f67183fd0591f1b692d1280903aca48"
    sha256 cellar: :any, arm64_tahoe:       "6ae8c2797339e688ca70e46bc3b5ed243731cd9a63bc97a6b3a47a7c02293d90"
    sha256 cellar: :any, arm64_sequoia:     "6478aec3aaf6c8cf81a53bc46f475971711dbdb31c9c6ec412d5794618baed35"
    sha256 cellar: :any, arm64_linux:       "e8c87ba045b2784abe3f46841803d377eecf2114f9f9ec0b7be0531e4fa1278f"
    sha256 cellar: :any, x86_64_linux:      "9943f7faf519e3b7643353a8241dc8d7a7025f0c8851d1b055d74780087d4a9f"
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
