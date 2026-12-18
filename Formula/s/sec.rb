class Sec < Formula
  desc "Event correlation tool for event processing of various kinds"
  homepage "https://simple-evcorr.sourceforge.net/"
  url "https://github.com/simple-evcorr/sec/releases/download/2.9.5/sec-2.9.5.tar.gz"
  sha256 "94d2690a29058fa4e449f00c299ea93c18c3bc2c22fda6935054d4d9d62396e9"
  license "GPL-2.0-or-later"

  bottle do
    manifest_sha256 "4192a644a4be2f459f2265dda39c9221c15c08e67cd8481702c6351ae8505530"
    sha256 cellar: :any_skip_relocation, all: "7ac5555f3b48c112484a49be8909c19ad5d8a0f81d776cd2f70d165e495b790a"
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
