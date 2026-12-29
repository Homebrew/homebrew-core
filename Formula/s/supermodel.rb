class Supermodel < Formula
  desc "Sega Model 3 arcade emulator"
  homepage "https://github.com/trzy/Supermodel"
  url "https://github.com/trzy/Supermodel/archive/refs/tags/v0.4-20261227-git-3593b9f.tar.gz"
  version "0.4-20261227-git-3593b9f"
  sha256 "a19f3527c5184b127467cfbf41e0502aec0650ad8619ac334477b3e235e05aca"
  license "GPL-3.0-or-later"
  head "https://github.com/trzy/Supermodel.git", branch: "master"

  bottle do
    manifest_sha256 "9114c1a945d510713f9b64ed060e5f1724b533ea6f3dac174dcf1d4b3410ffb5"
    sha256 cellar: :any, arm64_golden_gate: "fb2fb42babed987ed6ab125a9c7114d9f800177d6770574d903b2fc4ddfbaa70"
    sha256 cellar: :any, arm64_tahoe:       "f38bcaa72d2906fdabfac926ec446dcaef6a6560f09808b5dac68bf4fcec4dd2"
    sha256 cellar: :any, arm64_sequoia:     "f3cf2fe3eb1d2e7d5dec4dbd6410afad97b9a9ba4665162b84129a3147796069"
    sha256 cellar: :any, arm64_linux:       "275e114d050800ca2ace99abbb7a9878154ae8504a6642cd8b76597536e1be4a"
    sha256 cellar: :any, x86_64_linux:      "9de7e2faf0abb166568d143cb41dd46abb283298a9687eb3a163df774f42c2ff"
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
