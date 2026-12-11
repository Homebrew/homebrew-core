class Winetricks < Formula
  desc "Automatic workarounds for problems in Wine"
  homepage "https://github.com/Winetricks/winetricks"
  url "https://github.com/Winetricks/winetricks/archive/refs/tags/20260125.tar.gz"
  sha256 "2890bd9fbbade4638e58b4999a237273192df03b58516ae7b8771e09c22d2f56"
  license "LGPL-2.1-or-later"
  revision 1
  head "https://github.com/Winetricks/winetricks.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d{6,8})$/i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "9c8fee4bdd3c2ccb62d983f2d00d6cf3ec6a0c8eb1944e87856ed9710a9eaa56"
    sha256 cellar: :any_skip_relocation, all: "f37e77b2f9a4e2c95bdc62ea63ac823e80a290b8720118b0369144f7a293b3d4"
  end

  depends_on "cabextract"
  depends_on "sevenzip"

  uses_from_macos "unzip"

  deny_network_access!

  def install
    bin.install "src/winetricks"
    man1.install "src/winetricks.1"
  end

  test do
    system bin/"winetricks", "--version"
  end
end
