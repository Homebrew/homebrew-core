class Xdelta < Formula
  desc "Binary diff, differential compression tools"
  homepage "https://github.com/jmacd/xdelta"
  url "https://github.com/jmacd/xdelta/archive/refs/tags/v3.3.0.tar.gz"
  sha256 "9602d459a314df781aab4db67de4064047f77314ae6e5fadbdd3dc8605630280"
  license "GPL-2.0-or-later"
  compatibility_version 1

  bottle do
    manifest_sha256 "340f13845d2caae8700b7f3cbb6f30c95082fbb6f10f157562a9eec15e3d6a46"
    sha256 cellar: :any, arm64_golden_gate: "0a5e5a33c255030ed6ccec3f4f6ea45311de29c28884e9d870592fed8a5633ad"
    sha256 cellar: :any, arm64_tahoe:       "3eda038efce084b2f6502459d88a2bf5cc2feff132de4bf9dfe8841907849f56"
    sha256 cellar: :any, arm64_sequoia:     "fea8ff2c57caf62a419ccefd85b8158e04ad71028d629d37044777cce49e682d"
    sha256 cellar: :any, arm64_linux:       "61be3d00d6fc088dd02f577823915e976ed3b6a296f9a678844242ee24b247f4"
    sha256 cellar: :any, x86_64_linux:      "f7cbb36c99cd36e59767c19d04239e2b7fbbe313b9c6a9fd9ee99c68ef28f882"
  end

  depends_on "cmake" => :build
  depends_on "blake3"
  depends_on "xz"

  deny_network_access!

  def install
    # Fix library target to the same as `blake3` formula.
    inreplace "xdelta3/CMakeLists.txt",
              "set(XD3_ARMOR_LIBRARIES blake3)",
              "set(XD3_ARMOR_LIBRARIES BLAKE3::blake3)"

    args = %w[
      -DXD3_BUILD_TESTS=OFF
      -DXD3_LZMA_MODE=on
      -DHOMEBREW_ALLOW_FETCHCONTENT=ON
      -DFETCHCONTENT_FULLY_DISCONNECTED=ON
      -DFETCHCONTENT_TRY_FIND_PACKAGE_MODE=ALWAYS
    ]
    system "cmake", "-S", "xdelta3", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    system bin/"xdelta3", "config"
  end
end
