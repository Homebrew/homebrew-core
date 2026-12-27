class Mbpoll < Formula
  desc "Command-line utility to communicate with ModBus slave (RTU or TCP)"
  homepage "https://epsilonrt.fr"
  url "https://github.com/epsilonrt/mbpoll/archive/refs/tags/v1.5.5.tar.gz"
  sha256 "0d15bf4d52cfd684a6b3f55173a8a30bbcfb624c3ae54e12a5883fd94d9fd2ad"
  license "GPL-3.0-only"
  head "https://github.com/epsilonrt/mbpoll.git", branch: "master"

  bottle do
    manifest_sha256 "b1a853be1178bdd22662e92ff077383d77c5ec7ad46f23d50fed13f910012b0d"
    sha256 cellar: :any,                 arm64_golden_gate: "c6d8d1d6d2b87d6b529e058d147c0f1fb1cc3b2f0193fb147326a43da687d8a0"
    sha256 cellar: :any,                 arm64_tahoe:       "10b1218b9b816f0931d893ce7cc81f3e1af5a0cd16933c7bb299122281a409ca"
    sha256 cellar: :any,                 arm64_sequoia:     "475ec1a589ff0454a78f47daa221cde466f658eb94b0317a9b136f990fd17f1e"
    sha256 cellar: :any,                 arm64_sonoma:      "e9013365ba0618e900fd66bc89b9a44f0ada967d149edd8a5286ac2d8bc75b6d"
    sha256 cellar: :any,                 sonoma:            "be89f71b83662d272b2fe11a1cda6a2d666839014aea1f0cd97b09e006b72f37"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "325eeaf4fd666c7208fc4eb2c0094c9842331144663ef03200ebd8d8f783511c"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "bdca044ed55118e25a83d39bc6e463f614fffc7f2aff84d484855eaa8714b36b"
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
