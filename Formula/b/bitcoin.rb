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
  revision 1
  compatibility_version 1
  head "https://github.com/bitcoin/bitcoin.git", branch: "master"

  livecheck do
    url "https://bitcoincore.org/en/download/"
    regex(/latest version.*?v?(\d+(?:\.\d+)+)/i)
  end

  bottle do
    manifest_sha256 "e1656417f5a8af4cf34067b2a5e77c503d6b0c5a66e413aa634aaa5d26c890ae"
    sha256 cellar: :any, arm64_golden_gate: "8c3396253b6985a27a2a416779a6d1e754da77ee4facf9302a1f5c657e3e63f2"
    sha256 cellar: :any, arm64_tahoe:       "65658843f49b94a0cac915a73672b49c5bca624c0be42cd148295cc5b970b1ed"
    sha256 cellar: :any, arm64_sequoia:     "03ef5e6880dbe69eabbf705dafec232ddf1027a8a6160b6729137a20c24f0752"
    sha256 cellar: :any, arm64_linux:       "126fc739bde7b892da3ea73adba99fdc0902d5c1c4ffb70262fcae0ffd0d8845"
    sha256 cellar: :any, x86_64_linux:      "c4e2a8a936cf86c3422e080232b265ee794c5af9a8dd629d2c6e025402d79f2b"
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
