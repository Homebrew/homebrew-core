class Sec < Formula
  desc "Event correlation tool for event processing of various kinds"
  homepage "https://simple-evcorr.sourceforge.net/"
  url "https://github.com/simple-evcorr/sec/releases/download/2.9.5/sec-2.9.5.tar.gz"
  sha256 "94d2690a29058fa4e449f00c299ea93c18c3bc2c22fda6935054d4d9d62396e9"
  license "GPL-2.0-or-later"

  bottle do
    manifest_sha256 "237b44a281e148e86299f967e121f69999232ea0453caf9fe3d116cd74eff1c2"
    sha256 cellar: :any_skip_relocation, all: "07fe979d5000e2959a6fc6985220a23e0c34824a632c42d836ab8d2bdac0f100"
  end

  deny_network_access!

  def install
    bin.install "sec"
    man1.install "sec.man" => "sec.1"
  end

  test do
    system bin/"sec", "--version"
  end
end
