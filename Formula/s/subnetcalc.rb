class Subnetcalc < Formula
  desc "IPv4/IPv6 subnet calculator"
  homepage "https://www.nntb.no/~dreibh/subnetcalc/index.html"
  url "https://github.com/dreibh/subnetcalc/archive/refs/tags/subnetcalc-3.0.0.tar.gz"
  sha256 "cafbb79b5646abc1193e0376b888ae85de96911b6153bb155b869c66f5b67753"
  license "GPL-3.0-or-later"
  head "https://github.com/dreibh/subnetcalc.git", branch: "master"

  bottle do
    manifest_sha256 "116303778174bd3df48716b35cee1a7546af0eb9adbfe55f2baeccde6e47d3ca"
    sha256 arm64_golden_gate: "4325b86699e1b23bc3bce3b85c143b5d2438662d5e15780641197dcb59cd3381"
    sha256 arm64_tahoe:       "4e30b8f9a867bd5f175c347935865986c8b404ac6aaaf5efdf29010f037b3fca"
    sha256 arm64_sequoia:     "4e35f9083e812a2ec8c7e0b1591aee0b4344c2c139dd4d2f13a60374343c933e"
    sha256 arm64_linux:       "cbd0a43eed4bde60a617310aa11d4974aa07b8a681dfcd4e01ee474b4d2106b8"
    sha256 x86_64_linux:      "1679c5793dedd2b9b414b92ece5bcfdc548bfc2cd363087a38feeced2516eafb"
  end

  depends_on "cmake" => :build
  depends_on "gettext" => :build
  depends_on "libidn2"
  depends_on "libmaxminddb"

  on_macos do
    depends_on "gettext"
  end

  allow_network_access! :test

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    expected = <<~EOS
      Address       = 1.1.1.1
                      \e[34m0\e[0m\e[34m0\e[0m\e[34m0\e[0m\e[34m0\e[0m\e[34m0\e[0m\e[34m0\e[0m\e[34m0\e[0m\e[34m1\e[0m . \e[34m0\e[0m\e[34m0\e[0m\e[34m0\e[0m\e[34m0\e[0m\e[34m0\e[0m\e[34m0\e[0m\e[34m0\e[0m\e[34m1\e[0m . \e[34m0\e[0m\e[34m0\e[0m\e[34m0\e[0m\e[34m0\e[0m\e[34m0\e[0m\e[34m0\e[0m\e[34m0\e[0m\e[34m1\e[0m . \e[34m0\e[0m\e[34m0\e[0m\e[34m0\e[0m\e[34m0\e[0m\e[34m0\e[0m\e[34m0\e[0m\e[34m0\e[0m\e[34m1\e[0m
      Network       = 1.1.1.1 / 32
      Netmask       = 255.255.255.255
      Broadcast     = not needed on Point-to-Point links
      Wildcard Mask = 0.0.0.0
      Hex. Address  = 01010101
      Host Bits     = 0
      Max. Hosts    = 1   (2^0 - 0)
      Host Range    = { 1.1.1.1 - 1.1.1.1 }
      Properties    =
         - 1.1.1.1 is a HOST address in 1.1.1.1/32
         - Class A
      DNS Hostname  = one.one.one.one
    EOS
    assert_equal expected, shell_output("#{bin}/subnetcalc 1.1.1.1/32")
  end
end
