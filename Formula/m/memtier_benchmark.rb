class MemtierBenchmark < Formula
  desc "Redis and Memcache traffic generation and benchmarking tool"
  homepage "https://github.com/redis/memtier_benchmark"
  url "https://github.com/redis/memtier_benchmark/archive/refs/tags/2.6.2.tar.gz"
  sha256 "61c1f380a398740e99efe0dea14fb4d9c36b2d39cecda7794d9b24530d43f9b0"
  # https://github.com/redis/memtier_benchmark/blob/master/debian/copyright
  license all_of: [
    "GPL-2.0-or-later" => { with: "cryptsetup-OpenSSL-exception" },
    any_of: ["CC0-1.0", "BSD-2-Clause"], # deps/hdr_histogram/LICENSE.txt
  ]

  bottle do
    manifest_sha256 "f000d27fd0dbd4061f82ddfde11503731fc76cac64060b4df7a8e4775ac6e328"
    sha256 cellar: :any, arm64_golden_gate: "c8dfc31a8b8fb738e15f008b06dcd41a8148fae6a6b5d150dfc8688f737b44de"
    sha256 cellar: :any, arm64_tahoe:       "17bc11778aba5911433d83d0d8352b3fc6d15a2b88dda3d7cabd271b753c2635"
    sha256 cellar: :any, arm64_sequoia:     "422d4423b569e126093abf14d5e434688c84be88dab69e633a3dadd23a092ac5"
    sha256 cellar: :any, arm64_linux:       "59c434d5695c4b5fa8e1ca29cf428bf217c9a429118aab397dda352ca8bff76c"
    sha256 cellar: :any, x86_64_linux:      "89adead37cfdc054d114d958e25d5b5486b04236d6b7f9d750cf2b9ffb49bc46"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build
  depends_on "pkgconf" => :build
  depends_on "libevent"
  depends_on "openssl@4"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  allow_network_access! :test

  def install
    system "autoreconf", "--force", "--install", "--verbose"
    system "./configure", "--disable-silent-rules", *std_configure_args
    system "make"
    system "make", "install"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/memtier_benchmark --version")
    assert_match "ALL STATS", shell_output("#{bin}/memtier_benchmark -c 1 -t 1", 1)
  end
end
