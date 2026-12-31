class Lsusb < Formula
  desc "List USB devices, just like the Linux lsusb command"
  homepage "https://github.com/jlhonora/lsusb"
  url "https://github.com/jlhonora/lsusb/releases/download/1.1/lsusb-1.1.tar.gz"
  sha256 "34cfbbc0f532f00345c19aa28063cb8f959c205a9eaf18c6e1f166442f3b0586"
  license "MIT"

  bottle do
    rebuild 2
    manifest_sha256 "9e16e13babb17ba56bf8e5dfe7dd9a6700d4ed5f7756b2c70d02e69e8f7ae73f"
    sha256 cellar: :any_skip_relocation, all: "2bb1064f475b6066dde9e1ad55789b66bbc7335765f22ccd7e5961d20af59508"
  end

  depends_on :macos

  conflicts_with "lsusb-laniksj", "usbutils", because: "both provide an `lsusb` binary"

  deny_network_access!

  def install
    bin.install "lsusb"
    man8.install "man/lsusb.8"
  end

  test do
    output = shell_output(bin/"lsusb")
    assert_match(/^Bus [0-9]+ Device [0-9]+:/, output)
  end
end
