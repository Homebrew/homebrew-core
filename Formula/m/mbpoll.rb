class Mbpoll < Formula
  desc "Command-line utility to communicate with ModBus slave (RTU or TCP)"
  homepage "https://epsilonrt.fr"
  url "https://github.com/epsilonrt/mbpoll/archive/refs/tags/v1.5.6.tar.gz"
  sha256 "ee2565a7036eff3f18bf69a5494548e6f1c98aff5811965487c6985009e8f61d"
  license "GPL-3.0-only"
  head "https://github.com/epsilonrt/mbpoll.git", branch: "master"

  bottle do
    manifest_sha256 "f0a0032b99ba2873c6c3d3d622a66c3b0a6235575dece549f4974bdfb55926a0"
    sha256 cellar: :any, arm64_golden_gate: "cceb7e5e50061565ff1cd2815959fcc3adcc7a424cd489ced9bbdd64270cd1cb"
    sha256 cellar: :any, arm64_tahoe:       "a4fd859e717503a75270bdf9fe6993dcaa30be1f3d98acf895b45f980d47421e"
    sha256 cellar: :any, arm64_sequoia:     "97e0c8427ed0d21843dff7b29bd07c6e6bce508e9433ca922c60bcffc49a6271"
    sha256 cellar: :any, arm64_linux:       "d252543b01f72123585ac21044876e0add1511635aba9b2d614fec53dd8e5381"
    sha256 cellar: :any, x86_64_linux:      "e61766b90417b31ad3b9eac1d4d056294938e7d6dc4b286c55540d8247b70aaf"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "libmodbus"

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    # NOTE: using "1.0-0" and not "1.5.2"
    # upstream fix pr: https://github.com/epsilonrt/mbpoll/pull/58
    assert_match "1.0-0", shell_output("#{bin}/mbpoll -V")

    assert_match "Connection failed", shell_output("#{bin}/mbpoll -1 -o 0.01 -q -m tcp invalid.host 2>&1", 1)
  end
end
