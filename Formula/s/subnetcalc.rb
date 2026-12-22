class Subnetcalc < Formula
  desc "IPv4/IPv6 subnet calculator"
  homepage "https://www.nntb.no/~dreibh/subnetcalc/index.html"
  url "https://github.com/dreibh/subnetcalc/archive/refs/tags/subnetcalc-3.0.2.tar.gz"
  sha256 "39933b4032c18cf6a84f9c34f9b2cec4ef459e839f26854dbecf310e0061be6b"
  license "GPL-3.0-or-later"
  head "https://github.com/dreibh/subnetcalc.git", branch: "master"

  bottle do
    manifest_sha256 "f0f03541796cccb9980aa650808757dc58fd185ea13a9e671a4191d30aa037ce"
    sha256 arm64_golden_gate: "c0197bef3f5e7223975fc239e9c752c93e6d050b46cf41a26a0d58efca026167"
    sha256 arm64_tahoe:       "c6912fae263b6360f595c95b3420d75f0017fb8ae7a35dcb3e99fe51df10cd36"
    sha256 arm64_sequoia:     "35bb49ca0e3282050c81e9f5a0e2a14c55f93c524d884eb96d7a86cf42238f30"
    sha256 arm64_linux:       "301b3a1e2f4e71af909dc4b74d72dd8ceedc03fca2148a71e6f08a3e77ec762e"
    sha256 x86_64_linux:      "6a0e0b23e85b5678f596d389c1794b6243d288de06d9bd6c3d4b0f9641d16b7a"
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
