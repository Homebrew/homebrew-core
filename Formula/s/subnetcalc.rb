class Subnetcalc < Formula
  desc "IPv4/IPv6 subnet calculator"
  homepage "https://www.nntb.no/~dreibh/subnetcalc/index.html"
  url "https://github.com/dreibh/subnetcalc/archive/refs/tags/subnetcalc-3.0.1.tar.gz"
  sha256 "26cc28a101560f512b9e971ba6c453ecd8d95260a589ae4b192bdab65794754a"
  license "GPL-3.0-or-later"
  head "https://github.com/dreibh/subnetcalc.git", branch: "master"

  bottle do
    manifest_sha256 "c95db63d2ce50f7506f7d6794ee39aa17729e5eff550ef2139923c171607924c"
    sha256 arm64_golden_gate: "60f50605b721b305f4c7d3145deac3350fb69f98b035322beb55ee9086887977"
    sha256 arm64_tahoe:       "8ec2fd5f1dffa3c62b4d8b6cd104146a046a33d191e5fd88ee00cddecc28d87e"
    sha256 arm64_sequoia:     "8a88ece93c3e66221e1bc1ad5bfbb0d5c05b1768c391f4b59c0ca8e3875caa34"
    sha256 arm64_linux:       "f3617ac5712330b05b4081b9361048d752efa4bd0f9049c593ca5eb2959e85a4"
    sha256 x86_64_linux:      "78ada4fe1d6daf5cf0e582e9188106b5cf6366f68c14b9318c8621516878f08d"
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
