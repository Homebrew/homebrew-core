class Supermodel < Formula
  desc "Sega Model 3 arcade emulator"
  homepage "https://github.com/trzy/Supermodel"
  url "https://github.com/trzy/Supermodel/archive/refs/tags/v0.4-20261227-git-3593b9f.tar.gz"
  version "0.4-20261227-git-3593b9f"
  sha256 "a19f3527c5184b127467cfbf41e0502aec0650ad8619ac334477b3e235e05aca"
  license "GPL-3.0-or-later"
  head "https://github.com/trzy/Supermodel.git", branch: "master"

  bottle do
    manifest_sha256 "2c048081797a6ac5cd25f626cfe3f96dbc459f82529ab35ed3d53eb4d555ca77"
    sha256 cellar: :any, arm64_golden_gate: "54d9fff606a1e75a40a2ddce65a17fb7899bcf8f805fd3939b85d0dead5d2e49"
    sha256 cellar: :any, arm64_tahoe:       "31c2b701257f3118e173f7f58d5058912d4afe6ada0781df29beaf21167b9282"
    sha256 cellar: :any, arm64_sequoia:     "60703e77bebd571453b89f47eb0701bb9f6fd963c979ca6f775a405a51e7b256"
    sha256 cellar: :any, arm64_linux:       "4eb23e33c481832678fd4784233559d16057719093cb2bc937f12ec1766db103"
    sha256 cellar: :any, x86_64_linux:      "c5d4c1da7cd43c64ec193792959350e318419f8709a1f6a639abc154e70b90d7"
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
