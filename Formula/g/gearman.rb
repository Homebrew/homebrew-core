class Gearman < Formula
  desc "Application framework to farm out work to other machines or processes"
  homepage "https://gearman.org/"
  url "https://github.com/gearman/gearmand/releases/download/2.2.0/gearmand-2.2.0.tar.gz"
  sha256 "fec69ec0e893147a9eb8bfa203e173cc5598adc372e307fea12d587d13071d75"
  license "BSD-3-Clause"
  revision 1

  bottle do
    manifest_sha256 "8a8fd19f111a75c884d55ffa659813b4ab25f27df4b6cc9fdd646477c1e10d2e"
    sha256 cellar: :any, arm64_golden_gate: "bc63fb5d1d3376fb11728d74b1836fa94e0f3f5ca974b0feca4e4df8ba16dc1f"
    sha256 cellar: :any, arm64_tahoe:       "ab42889a6b05783de808400003ae4c75958f7733732ec520d4746fef75dba0bf"
    sha256 cellar: :any, arm64_sequoia:     "2713902ed48ba6305f3471d42ed4ca4895830580dac9e1f6b098d1d3a41e6e9f"
    sha256               arm64_linux:       "8a575f0e59e46bf1b397bf261171f638b156599fedb59c659b0910c91853d6de"
    sha256               x86_64_linux:      "606ff6e3381f269b88e55efe9bfa76d2bd35786397f3345f67e67adcd9276f23"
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
