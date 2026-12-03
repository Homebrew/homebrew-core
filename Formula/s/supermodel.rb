class Supermodel < Formula
  desc "Sega Model 3 arcade emulator"
  homepage "https://github.com/trzy/Supermodel"
  url "https://github.com/trzy/Supermodel/archive/refs/tags/v0.4-20261202-git-0277858.tar.gz"
  version "0.4-20261202-git-0277858"
  sha256 "e5da32f60058b262fe7ad4112fa8d8ed4dd6129a6332e0a65f1b3889266f398f"
  license "GPL-3.0-or-later"
  head "https://github.com/trzy/Supermodel.git", branch: "master"

  bottle do
    manifest_sha256 "72646dcb36e85a9b0432f7647b87ac5153bb5e243cb845295c297e1d41a50e45"
    sha256 cellar: :any, arm64_golden_gate: "dca90741bc1984d73effce97639b69218542164d0e5b7614cdbbddc86792512d"
    sha256 cellar: :any, arm64_tahoe:       "5dce31d43d1ed14d68ba9c65df1354dd5e6f19ec4ec1367b532f73e22344551a"
    sha256 cellar: :any, arm64_sequoia:     "8aece1fa88953eb91d5df8f4b8bd755c7ef3073d28f9f527eb9deb70f241d494"
    sha256 cellar: :any, arm64_linux:       "92779ad2c58c76276536331fff98a1733944eb7919b8a1358a4cf6d8f1152bf4"
    sha256 cellar: :any, x86_64_linux:      "dbba1a9499393f3479e8f9d2ce0df1bc893cdfd4fe0d5f1731a423c697bbeab8"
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
    system bin/"supermodel", "-print-games"
  end
end
