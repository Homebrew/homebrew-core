class Groestlcoin < Formula
  desc "Decentralized, peer to peer payment network"
  homepage "https://www.groestlcoin.org/groestlcoin-core-wallet/"
  url "https://github.com/Groestlcoin/groestlcoin/releases/download/v32.1/groestlcoin-32.1.tar.gz"
  sha256 "aef409fecb3e6ed69bda4ae3405e0bd86a21e00f5092d6b05368a88917aa9b2b"
  license "MIT"
  revision 2
  head "https://github.com/groestlcoin/groestlcoin.git", branch: "master"

  bottle do
    manifest_sha256 "6e630bb644412f0765104238c4de141aa3241afe24e6a344dbc6182b9ecae0a2"
    sha256 cellar: :any, arm64_golden_gate: "1c614708a135e3200ec6161c2a4903aacee2785b62ca3edef6221742b55938ce"
    sha256 cellar: :any, arm64_tahoe:       "0cdfd2d27db1f2ffbd7eb09bba01265ffd1708a4561552e06bfba9b577f2e781"
    sha256 cellar: :any, arm64_sequoia:     "6a35507af364644cb22b9d0a5b81604c25aee558a707b864defb1118732889f7"
    sha256 cellar: :any, arm64_linux:       "47dfd4515326f8a241b1fb6120cbc6a0c88687a07f9214063b073a78d00c2710"
    sha256 cellar: :any, x86_64_linux:      "33c2ac062f2a34540364d1c43e3769f7469cb10fe1bd8548b2debccc6d214aa0"
  end

  depends_on "boost" => :build
  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "capnp"
  depends_on "libevent"
  depends_on "zeromq"

  uses_from_macos "sqlite"

  on_linux do
    depends_on "util-linux" => :build # for `hexdump`
  end

  fails_with :gcc do
    version "7" # fails with GCC 7.x and earlier
    cause "Requires std::filesystem support"
  end

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", "-DWITH_ZMQ=ON", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
    pkgshare.install "share/rpcauth"
  end

  service do
    run opt_bin/"groestlcoind"
  end

  test do
    system bin/"groestlcoin-tx", "-txid", "0100000001000000000000000000000000000000000000000000000000000" \
                                          "0000000000000ffffffff0a510101062f503253482fffffffff0100002cd6" \
                                          "e2150000232103e26025c37d6d0d968c9dabcc53b029926c3a1f9709df97c" \
                                          "11a8be57d3fa0599cac00000000"
  end
end
