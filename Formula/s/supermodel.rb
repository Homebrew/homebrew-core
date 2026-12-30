class Supermodel < Formula
  desc "Sega Model 3 arcade emulator"
  homepage "https://github.com/trzy/Supermodel"
  url "https://github.com/trzy/Supermodel/archive/refs/tags/v0.4-20261230-git-62e9a3a.tar.gz"
  version "0.4-20261230-git-62e9a3a"
  sha256 "76162c38bbefd1492b192a5618d241bc6b835426ee08cbeb402da9e95224fb57"
  license "GPL-3.0-or-later"
  head "https://github.com/trzy/Supermodel.git", branch: "master"

  bottle do
    manifest_sha256 "398a5b372da161a864f3f452b524625288b1402cfccd7115deb25a604db0e779"
    sha256 cellar: :any, arm64_golden_gate: "486756a9595b5e8b10075f16295101c695c05aedc92439237ce16399923e3d7d"
    sha256 cellar: :any, arm64_tahoe:       "ed9c3ab761eaf3ed5e43ac90da0ca898ed0df61387bf8b8b5018b7f78748a8a3"
    sha256 cellar: :any, arm64_sequoia:     "e49c12450440b66e24bd42559ee26960b99502a2c3cbceef4b10697e2066d8a0"
    sha256 cellar: :any, arm64_linux:       "474555ad4c04b4666996fef0228ee9d58feabb67dd86690e41bef1b79aad46bd"
    sha256 cellar: :any, x86_64_linux:      "291f2ec2a876ccf578637139c7089986ecfe9ddc7c15b485076c5e02cc7eec16"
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
