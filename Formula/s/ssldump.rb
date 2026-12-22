class Ssldump < Formula
  desc "SSLv3/TLS network protocol analyzer"
  homepage "https://adulau.github.io/ssldump/"
  url "https://github.com/adulau/ssldump/archive/refs/tags/v2.0.tar.gz"
  sha256 "87ba2e0c9cbaea1ee5e4bd5cc49b6f01b97cec733b01578a7fa4fb7eaf77b497"
  license "BSD-4-Clause"

  bottle do
    manifest_sha256 "daa8da436bbdbf7edd6027fa93b873483c4d287d6c0cb9d12622735a06b938ce"
    sha256 cellar: :any, arm64_golden_gate: "654f34e67e654d56afa4d7f6d9d1e95a4946b2ce814b7d832aad00006d9a7522"
    sha256 cellar: :any, arm64_tahoe:       "397d386d527b5ca2135eec41a71137fb938036034654952946e4b694f2e4e598"
    sha256 cellar: :any, arm64_sequoia:     "328994fe8fb3b0ee95d197ec552f4cdcac4431c85341769cd626d08056b2f135"
    sha256 cellar: :any, arm64_linux:       "4757c5b210abda3f7073ad69412ffbeae18084b35cf5dd6ffd3782acd9fba71d"
    sha256 cellar: :any, x86_64_linux:      "bea6dca713cdfae8d60d1438b39a145e5f1bff995739588c5f363a78cffaa65e"
  end

  depends_on "cmake" => :build
  depends_on "json-c"
  depends_on "libnet"
  depends_on "libpcap"
  depends_on "openssl@4"

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    system bin/"ssldump", "-v"
  end
end
