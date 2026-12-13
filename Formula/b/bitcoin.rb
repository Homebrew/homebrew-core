class Bitcoin < Formula
  desc "Decentralized, peer to peer payment network"
  homepage "https://bitcoincore.org/"
  url "https://bitcoincore.org/bin/bitcoin-core-32.1/bitcoin-32.1.tar.gz"
  sha256 "a5f2f61e32cf7f790641c9ec306a3c88ca7b5a556946956b1f35ffd7e27813f9"
  license all_of: [
    "MIT",
    "BSD-3-Clause", # src/crc32c, src/leveldb
    "BSL-1.0", # src/tinyformat.h
  ]
  revision 2
  compatibility_version 1
  head "https://github.com/bitcoin/bitcoin.git", branch: "master"

  livecheck do
    url "https://bitcoincore.org/en/download/"
    regex(/latest version.*?v?(\d+(?:\.\d+)+)/i)
  end

  bottle do
    manifest_sha256 "06e6a4e8c2295f324a55b5cd6a818879230cfcc5322d645c32034fd7d102f6a2"
    sha256 cellar: :any, arm64_golden_gate: "10e855b199c29f84fa80a5c19ff07626f57db4952785b11c8cbb6f4587207607"
    sha256 cellar: :any, arm64_tahoe:       "9ca932a3d5098c2c27858cb0bdeef2b42969c4f0b847bf8740bd02962241ed3c"
    sha256 cellar: :any, arm64_sequoia:     "9c3dc58eaa2545f84c2f5126453156c95a580187fd63f4ac4fe2dade4b61772d"
    sha256 cellar: :any, arm64_linux:       "2aa1bc646aa566464d71197a3c62a4a1df1e74674337cb67883d826d39000cb4"
    sha256 cellar: :any, x86_64_linux:      "13b779234747749d60b3537aa452ff1e16151ed0f4d5b08a6c2673fc44a69964"
  end

  depends_on "boost" => :build
  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "capnp"
  depends_on "libevent"
  depends_on "zeromq"

  uses_from_macos "sqlite"

  on_macos do
    depends_on macos: :sonoma # Needs C++20 features not available on Ventura
  end

  fails_with :gcc do
    version "11"
    cause "Requires C++ 20"
  end

  deny_network_access!

  def install
    ENV.runtime_cpu_detection
    args = %w[
      -DWITH_ZMQ=ON
    ]
    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
    pkgshare.install "share/rpcauth"
  end

  service do
    run opt_bin/"bitcoind"
  end

  test do
    ENV["TMPDIR"] = testpath

    # sock_tests bind TCP sockets on loopback, which the network sandbox denies
    system bin/"bitcoin", "test", "--run_test=!sock_tests"
  end
end
