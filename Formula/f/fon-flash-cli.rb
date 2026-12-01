class FonFlashCli < Formula
  desc "Flash La Fonera and Atheros chipset compatible devices"
  homepage "https://www.gargoyle-router.com/wiki/doku.php?id=fon_flash"
  url "https://github.com/ericpaulbishop/gargoyle/archive/refs/tags/v1.15.1.tar.gz"
  sha256 "c9db3c4c6ca5fc40ac18140f6368a58c16d862f4d57550ec5aaa3a0d16807ca9"
  license "GPL-2.0-or-later"
  head "https://github.com/ericpaulbishop/gargoyle.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "4a2f6833a9e8809197c0f9e777bba83e7394ca367f4380ac40a9ab51e453161a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c941f7f08fa5b28410381ed04d81fb8e1b56d7288819e86060e2c6bf4075244e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "31021f43851a452e9520005485716a3618cbd53f22a98b9def5bc24defb343d2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2cc545da382ed437909ca8756ec5da44b3e0b0e1ad697f077ede2f537e3e9623"
    sha256 cellar: :any,                 arm64_linux:       "2b024b1a09cbb1a497ada7738517c91a33f31490b146cafa78ceaf55f83c193a"
    sha256 cellar: :any,                 x86_64_linux:      "9affde920084da517235cff2c3d1bcc64444d3c6c858956d260fb16e6838f357"
  end

  uses_from_macos "libpcap"

  deny_network_access!

  def install
    cd "fon-flash" do
      system "make", "fon-flash"
      bin.install "fon-flash"
    end
  end

  test do
    system bin/"fon-flash"
  end
end
