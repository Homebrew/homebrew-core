class Supermodel < Formula
  desc "Sega Model 3 arcade emulator"
  homepage "https://github.com/trzy/Supermodel"
  url "https://github.com/trzy/Supermodel/archive/refs/tags/v0.4-20261210-git-48a9ee5.tar.gz"
  version "0.4-20261210-git-48a9ee5"
  sha256 "1c0b96f6b7dc76acec4f2bc6beb4e280c3aa34ad6ebff78b76673f5424c2052f"
  license "GPL-3.0-or-later"
  head "https://github.com/trzy/Supermodel.git", branch: "master"

  bottle do
    manifest_sha256 "de802bd2463dcdb04b0a533d0b47bb15b14e1959cbea9ba8b66149f0de730137"
    sha256 cellar: :any, arm64_golden_gate: "c9cf106e3ace8d93b2219f9634c656c1fc9a3fa1a77dd422e834ec7b932b734e"
    sha256 cellar: :any, arm64_tahoe:       "fb7540b27d53ce29914961a7eb44fa05bf4301e96594d3f80967d4e2f81c6634"
    sha256 cellar: :any, arm64_sequoia:     "f6c045aa6d42161b01cc0458a9a586f5d7b42156c09fd6d8bbeeb3bd5d2fa4c1"
    sha256 cellar: :any, arm64_linux:       "2fb52735837e4566fb867880dbccf71bd392b6b9a52e4416f525c134484cf157"
    sha256 cellar: :any, x86_64_linux:      "3f0f1796f435dac964409bc360c549b879dca9da5f7235ac9df9bd6e84934106"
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
