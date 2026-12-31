class Lsusb < Formula
  desc "List USB devices, just like the Linux lsusb command"
  homepage "https://github.com/jlhonora/lsusb"
  url "https://github.com/jlhonora/lsusb/releases/download/1.1/lsusb-1.1.tar.gz"
  sha256 "34cfbbc0f532f00345c19aa28063cb8f959c205a9eaf18c6e1f166442f3b0586"
  license "MIT"

  bottle do
    manifest_sha256 "d10ff55eb495fbf28ace1dc1139dce4eb535d663321cfeb560d60efe1d3b485f"
    sha256 cellar: :any_skip_relocation, all: "2b6182ad4cd3eb92e3fe6d5e361a57fed507f8623546d4853cbfff1baebc739a"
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
