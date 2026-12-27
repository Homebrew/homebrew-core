class Supermodel < Formula
  desc "Sega Model 3 arcade emulator"
  homepage "https://github.com/trzy/Supermodel"
  url "https://github.com/trzy/Supermodel/archive/refs/tags/v0.4-20261225-git-f0b5773.tar.gz"
  version "0.4-20261225-git-f0b5773"
  sha256 "a93208bcd091d94257e08a500f4b0bfc71ea51ba133d016c0d4de31d42ea2c95"
  license "GPL-3.0-or-later"
  head "https://github.com/trzy/Supermodel.git", branch: "master"

  bottle do
    manifest_sha256 "0ef5a6642b9d72e0e633d3729d85588024004331863b2ad51a339050e4512236"
    sha256 cellar: :any, arm64_golden_gate: "ed1ef1e262b94ddbafbc8df611b78fd0975ca760adec04ff55ec7114a5c24d67"
    sha256 cellar: :any, arm64_tahoe:       "8cc4f6977b24679e3e878c3c3de7699cb3b16930d8ecef15a74a9bfa963c661d"
    sha256 cellar: :any, arm64_sequoia:     "b3ed1f74092c3b124a728f2a465e281c1602112e31a1cdc3e9927aad98fdaf35"
    sha256 cellar: :any, arm64_linux:       "af4c94efb24a0a0b92ff11e5fd4ebada0ba8230057f33a5cdb58ee6e6ebee3dd"
    sha256 cellar: :any, x86_64_linux:      "a57be1a05d66460e633bd4aa4505308a5ebe9b6a2f661d729d398100a7e11cc4"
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
