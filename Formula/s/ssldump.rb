class Ssldump < Formula
  desc "SSLv3/TLS network protocol analyzer"
  homepage "https://adulau.github.io/ssldump/"
  url "https://github.com/adulau/ssldump/archive/refs/tags/v2.0.tar.gz"
  sha256 "87ba2e0c9cbaea1ee5e4bd5cc49b6f01b97cec733b01578a7fa4fb7eaf77b497"
  license "BSD-4-Clause"

  bottle do
    rebuild 1
    manifest_sha256 "2ee1443f9d2d54a46942abcd32724ab073f2616b7827062cfda70c08802b3a47"
    sha256 cellar: :any, arm64_golden_gate: "b6444524a1cf0bb3ba16def4e78ff1955b668e57f4b9e9ee07f4af4d34ee1d8c"
    sha256 cellar: :any, arm64_tahoe:       "386173fb9a9558e4ad366c1a30fedcd370c0bd881c6d25b6bf9d5ea986ea5bef"
    sha256 cellar: :any, arm64_sequoia:     "3d96edb652a4ca6bc5f3d94ee144b0eb326af7211056f536412a2b26dc24b9dd"
    sha256 cellar: :any, arm64_linux:       "465a4486ae852499365c33840ff9a46c6175d57fc7786d36d495c7efdf068bef"
    sha256 cellar: :any, x86_64_linux:      "472d6e07dcb4c18244e5c9b494200e4171cd1fbe6a8d61859e5ff6b689206d82"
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
