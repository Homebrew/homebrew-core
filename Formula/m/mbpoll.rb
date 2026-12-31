class Mbpoll < Formula
  desc "Command-line utility to communicate with ModBus slave (RTU or TCP)"
  homepage "https://epsilonrt.fr"
  url "https://github.com/epsilonrt/mbpoll/archive/refs/tags/v1.5.10.tar.gz"
  sha256 "1924a412bcd5c1e81f7c3983b8d310475cef83c37bbae6f9f40cfcff3b378f2c"
  license "GPL-3.0-only"
  head "https://github.com/epsilonrt/mbpoll.git", branch: "master"

  bottle do
    manifest_sha256 "840f808dfc9ebcf9338f99c43e05898d02ebbaf8823689f345ac83497432f5a5"
    sha256 cellar: :any, arm64_golden_gate: "b0d62088198628b00be2376ba9bf5dd64609f725aa39d9cb41405dd37c78cb3e"
    sha256 cellar: :any, arm64_tahoe:       "d0ef659fd50bf4cb7cb2b1602257154f98536a40b3304146da8c56264382f433"
    sha256 cellar: :any, arm64_sequoia:     "411f8b44577a5d3656e9d1c02fd0695d329806d2639214c33ff54a7a6a6bb762"
    sha256 cellar: :any, arm64_linux:       "af5b2303881263cdf1231a95b8d48e2a7e80e7ae66ad4b7f973179f67d6dedec"
    sha256 cellar: :any, x86_64_linux:      "f11bf61806dacd9c4b51710247842801736a835187f23921c249747eefb3c70a"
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
