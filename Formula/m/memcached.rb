class Memcached < Formula
  desc "High performance, distributed memory object caching system"
  homepage "https://memcached.org/"
  url "https://www.memcached.org/files/memcached-1.6.46.tar.gz"
  sha256 "a2a91689bfef6b773d7c7d4ddeaf9ceaf6b765e496fe62126db04c5251d0c33e"
  license "BSD-3-Clause"
  compatibility_version 1

  livecheck do
    url :homepage
    regex(/href=.*?memcached[._-]v?(\d+(?:\.\d+){2,})\./i)
  end

  bottle do
    manifest_sha256 "7618a232614f235160f7c5aa9456edae8c3e27a6f78741859117353d5118cb7f"
    sha256 cellar: :any, arm64_golden_gate: "a891294e9915a060510cf9c68b5ee1a80acf0f82497ce6b37e6720aea0dba174"
    sha256 cellar: :any, arm64_tahoe:       "aceb92e0e428380a13d240ac74a837fd8267cfc93936a9482798688ddfd82309"
    sha256 cellar: :any, arm64_sequoia:     "0b40610fa5317580c3ba93928fbe59bf3c3e03a8cc01f0321795b0eb93aeefe0"
    sha256 cellar: :any, arm64_linux:       "4fc96969479d5438c343c3635d81a168430110244e0118593f2ae9e2a9b22bed"
    sha256 cellar: :any, x86_64_linux:      "69b2c7627da8734d527a78ab5afdf3fb3acbf964e70d8940a71bcf470786e3b6"
  end

  head do
    url "https://github.com/memcached/memcached.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
  end

  depends_on "pkgconf" => :build
  depends_on "libevent"
  depends_on "openssl@4"

  allow_network_access! :test

  def install
    # Workaround to disable sandbox feature due to https://github.com/memcached/memcached/issues/1313
    ENV["ac_cv_header_sandbox_h"] = "no" if OS.mac? && MacOS.version >= :golden_gate

    system "./autogen.sh" if build.head?
    system "./configure", "--disable-coverage", "--enable-tls", *std_configure_args
    system "make", "install"
  end

  service do
    run [opt_bin/"memcached", "-l", "localhost"]
    working_dir HOMEBREW_PREFIX
    keep_alive true
    run_type :immediate
  end

  test do
    pidfile = testpath/"memcached.pid"
    port = free_port
    args = %W[
      --listen=127.0.0.1
      --port=#{port}
      --daemon
      --pidfile=#{pidfile}
    ]
    args << "--user=#{ENV["USER"]}" if OS.linux? && ENV["HOMEBREW_GITHUB_ACTIONS"]
    system bin/"memcached", *args
    sleep 1
    assert_path_exists pidfile, "Failed to start memcached daemon"
    pid = (testpath/"memcached.pid").read.chomp.to_i
    Process.kill "TERM", pid
  end
end
