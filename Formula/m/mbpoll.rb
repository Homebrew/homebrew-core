class Mbpoll < Formula
  desc "Command-line utility to communicate with ModBus slave (RTU or TCP)"
  homepage "https://epsilonrt.fr"
  url "https://github.com/epsilonrt/mbpoll/archive/refs/tags/v1.5.7.tar.gz"
  sha256 "772d8c4017ba783707cd3bf4eaf12b6442f71f7c7931a528393ffcdccba1243e"
  license "GPL-3.0-only"
  head "https://github.com/epsilonrt/mbpoll.git", branch: "master"

  bottle do
    manifest_sha256 "b83e8c0a81f6ddfe7abfe6800e4351fa938c8b60bf886273a0bf41ae84c62f34"
    sha256 cellar: :any, arm64_golden_gate: "c39db4cd0d13ce9415081af70ea240cde7109fa4d73376a285d25c5549ad89eb"
    sha256 cellar: :any, arm64_tahoe:       "7e4ad894b3123c019466c0ac4e8674af22312fe873d409aead9fbc7ec0b5c8e7"
    sha256 cellar: :any, arm64_sequoia:     "59495924e80a1fddf530355110dde037496d1bab51c3614eddcf2fd4d3b0a0b8"
    sha256 cellar: :any, arm64_linux:       "afa761ab4b1db7be9407cd34a90b17d40c43332c69e716a0a3840fb2c60d1907"
    sha256 cellar: :any, x86_64_linux:      "c3961b242064cb43b2011eb3adb6e3c04621f0088b567dbeff82d4763fe2fec3"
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
    assert_match version.to_s, shell_output("#{bin}/mbpoll -V").tr("-", ".")

    assert_match "Connection failed", shell_output("#{bin}/mbpoll -1 -o 0.01 -q -m tcp invalid.host 2>&1", 1)
  end
end
