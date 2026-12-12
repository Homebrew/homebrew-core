class Gearman < Formula
  desc "Application framework to farm out work to other machines or processes"
  homepage "https://gearman.org/"
  url "https://github.com/gearman/gearmand/releases/download/2.2.0/gearmand-2.2.0.tar.gz"
  sha256 "fec69ec0e893147a9eb8bfa203e173cc5598adc372e307fea12d587d13071d75"
  license "BSD-3-Clause"
  revision 1

  bottle do
    rebuild 1
    manifest_sha256 "78f834fd2fe041c2ba27c1dddec675286e684e38c0ca562ba7b39652a34aa064"
    sha256 cellar: :any, arm64_golden_gate: "8dd6a745a19c2fb4cdb865fab69b804c3d870863e8f521cb0c088211bc701611"
    sha256 cellar: :any, arm64_tahoe:       "35fdab6d4d21d818bff9d15fb67152659d612b1ef0d78ae4cac5f2455934a857"
    sha256 cellar: :any, arm64_sequoia:     "f504190a44b9d63a8ecb261645555a39bb4ba2d987fabb2007fe85cdc298a146"
    sha256 cellar: :any, arm64_linux:       "a9a9b2c565f205355591072bbf1b9e72714b5c3fa80cd5c12dabb43a88864f0d"
    sha256 cellar: :any, x86_64_linux:      "d663e5aa32987c740d98e51fcc1f238dfb0d62c84ba209880d6edda0ca2b16d3"
  end

  depends_on "pkgconf" => :build
  depends_on "sphinx-doc" => :build
  depends_on "boost"
  depends_on "libevent"
  depends_on "libmemcached"

  uses_from_macos "gperf" => :build
  uses_from_macos "sqlite"

  on_linux do
    depends_on "libuuid"
  end

  deny_network_access!

  def install
    args = %W[
      --prefix=#{prefix}
      --localstatedir=#{var}
      --disable-silent-rules
      --disable-dependency-tracking
      --disable-cyassl
      --disable-hiredis
      --disable-libdrizzle
      --disable-libpq
      --disable-libtokyocabinet
      --disable-ssl
      --enable-libmemcached
      --with-boost=#{formula_opt_prefix("boost")}
      --with-memcached=#{formula_opt_bin("memcached")}/memcached
      --with-sqlite3
      --without-mysql
      --without-postgresql
    ]

    (var/"log").mkpath
    system "./configure", *args
    system "make", "install"
  end

  service do
    run opt_sbin/"gearmand"
  end

  test do
    assert_match(/gearman\s*Error in usage/, shell_output("#{bin}/gearman --version 2>&1", 1))
  end
end
