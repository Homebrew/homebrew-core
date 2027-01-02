class Bitcoin < Formula
  desc "Decentralized, peer to peer payment network"
  homepage "https://bitcoincore.org/"
  url "https://bitcoincore.org/bin/bitcoin-core-32.2/bitcoin-32.2.tar.gz"
  sha256 "690b67bddadc5e86f12b375b23524f55d33608d39278d0d0e5391af59d19bc6b"
  license all_of: [
    "MIT",
    "BSD-3-Clause", # src/crc32c, src/leveldb
    "BSL-1.0", # src/tinyformat.h
  ]
  compatibility_version 1
  head "https://github.com/bitcoin/bitcoin.git", branch: "master"

  livecheck do
    url "https://bitcoincore.org/en/download/"
    regex(/latest version.*?v?(\d+(?:\.\d+)+)/i)
  end

  bottle do
    manifest_sha256 "b1d735ef72ab36b4438bb7e6498158aaebccc374f248ee5ea09be74e36c32b66"
    sha256 cellar: :any, arm64_golden_gate: "20bae12c5055efee8d93570f4ad91429bd25bc1cee2ea48a5db7837054acb7b3"
    sha256 cellar: :any, arm64_tahoe:       "08bcce9db7d150bef2ab77ccf2c86f7f3950d1bfaf335cba2e0df3beaea16615"
    sha256 cellar: :any, arm64_sequoia:     "45bc98a4906ab22ff0335f839526117ce35262927d5115db18f76c5a6ae9a358"
    sha256 cellar: :any, arm64_linux:       "06c08b56e530a7fdb505ce6a0fdb492b5617b99566cc39f6458110919190e3ac"
    sha256 cellar: :any, x86_64_linux:      "222beb923d9bad5b01aedca839a29564596ae26dcfb466531122671fe792943d"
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
