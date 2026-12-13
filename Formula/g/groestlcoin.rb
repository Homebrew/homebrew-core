class Groestlcoin < Formula
  desc "Decentralized, peer to peer payment network"
  homepage "https://www.groestlcoin.org/groestlcoin-core-wallet/"
  url "https://github.com/Groestlcoin/groestlcoin/releases/download/v32.1/groestlcoin-32.1.tar.gz"
  sha256 "aef409fecb3e6ed69bda4ae3405e0bd86a21e00f5092d6b05368a88917aa9b2b"
  license "MIT"
  revision 1
  head "https://github.com/groestlcoin/groestlcoin.git", branch: "master"

  bottle do
    manifest_sha256 "549f205d46808bd34d34061968909c145505141177eb7b42ed223a9c3305291e"
    sha256 cellar: :any, arm64_golden_gate: "918dcf311c197f586146c7bcba5f26825bbf6adba592090dc38adecbf36aa7cf"
    sha256 cellar: :any, arm64_tahoe:       "703dc610a5314074f99fdbdb757163f38d06ffc4d6187527fc9d82eac3a49ad1"
    sha256 cellar: :any, arm64_sequoia:     "9c86aed76362809b2844bb6e9f9878c7f66e437e13f2642e67f0243d08583463"
    sha256 cellar: :any, arm64_linux:       "7b80e8c2fb0cf8ba122d0807d852d4ea15111ccce40073f5fd6025b6d74fcdfa"
    sha256 cellar: :any, x86_64_linux:      "3cdd25165d16dcd6546325a8f594049d5293e802f387739dc37f5a5cd711608e"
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
