class Supermodel < Formula
  desc "Sega Model 3 arcade emulator"
  homepage "https://github.com/trzy/Supermodel"
  url "https://github.com/trzy/Supermodel/archive/refs/tags/v0.4-20261218-git-1e71a77.tar.gz"
  version "0.4-20261218-git-1e71a77"
  sha256 "8f13cbb9c95dc3c79e4b8abc5d99f2e3d5b92d7c85be3fe887bdfb1172a4dc8a"
  license "GPL-3.0-or-later"
  head "https://github.com/trzy/Supermodel.git", branch: "master"

  bottle do
    manifest_sha256 "3c629ab7b329f8fc5bd07115dbc46c860ca5533024f399bb45fe5b1e1e40f8c0"
    sha256 cellar: :any, arm64_golden_gate: "428dd9938eb09547d608ad532f3cfd08da3f5f32b2d97dda63110f8419764d2f"
    sha256 cellar: :any, arm64_tahoe:       "abc7bc811f7d9598525277c296af77bd221b7ce17fd2bb58cd7a0ed157fc98f4"
    sha256 cellar: :any, arm64_sequoia:     "df74ba796fee9adc4c644c3a63e8c068eb9a10abf236fa5ba2f98078a90c25ab"
    sha256 cellar: :any, arm64_linux:       "b16a506bf03016e811010c514125bc75db6f5060c5ac03448f3840af59fcb597"
    sha256 cellar: :any, x86_64_linux:      "2a2b393ee6c102a0f1f6d51369ccec018ea101e688a63de89701b9f09adf8fc9"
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
