class Supermodel < Formula
  desc "Sega Model 3 arcade emulator"
  homepage "https://github.com/trzy/Supermodel"
  url "https://github.com/trzy/Supermodel/archive/refs/tags/v0.4-20261202-git-0277858.tar.gz"
  version "0.4-20261202-git-0277858"
  sha256 "e5da32f60058b262fe7ad4112fa8d8ed4dd6129a6332e0a65f1b3889266f398f"
  license "GPL-3.0-or-later"
  head "https://github.com/trzy/Supermodel.git", branch: "master"

  bottle do
    manifest_sha256 "29d341e08a46c8b19cecc57ea5cb781a18a4861f51b14874a703537b799961eb"
    sha256 cellar: :any, arm64_golden_gate: "66a6c9742e5a70aecfc11902566cf69b9f1c9a4a2ea297d53c958adb16ade53c"
    sha256 cellar: :any, arm64_tahoe:       "05b791580848f8e492fd68d8d269d093cfbbb6eaccb94303edc7b83334a75b44"
    sha256 cellar: :any, arm64_sequoia:     "7fd6ee4888a9b07e5c649a5be996bfd3653fe665b3a624086489d991828683be"
    sha256 cellar: :any, arm64_linux:       "f1f541433655d1e75e1ea1d0c276cff66c0378fca9284ede0dca7706e9ee0c6e"
    sha256 cellar: :any, x86_64_linux:      "d9d9b228c146a5cc2eaf86766588a13847e619aa3de594fe266ed4ad31fd0c8d"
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
