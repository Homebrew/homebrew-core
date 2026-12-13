class Memcached < Formula
  desc "High performance, distributed memory object caching system"
  homepage "https://memcached.org/"
  url "https://www.memcached.org/files/memcached-1.6.47.tar.gz"
  sha256 "1a8ecf423b528147f8fb7a1ef36228e09e705ca58f8f8aa2efc09e7d43b5b13e"
  license "BSD-3-Clause"
  compatibility_version 1

  livecheck do
    url :homepage
    regex(/href=.*?memcached[._-]v?(\d+(?:\.\d+){2,})\./i)
  end

  bottle do
    manifest_sha256 "92d44723e8f8663faf9ad0970fe7cec026a17c42a8d43afdb0545ea74324fd9d"
    sha256 cellar: :any, arm64_golden_gate: "f28df70f49564383b0507be2233b0e3b121c4b4d20e68ba87c5e8164f89e67ff"
    sha256 cellar: :any, arm64_tahoe:       "f192e3a1be6a65e237ca352f8c1325d01ea91fd1360f9e87e2eb8623644067d3"
    sha256 cellar: :any, arm64_sequoia:     "885e7ba71a79eefede1c4af1e517de57a17858fc1c912c8259dd3a9a06aa4f7b"
    sha256 cellar: :any, arm64_linux:       "52d75e07611b9a7eb2daa84cf34e52ef9d055d99930cfdec780f204195ad54e1"
    sha256 cellar: :any, x86_64_linux:      "e0dd3c7ae448e80be54b781d89a19ab7e2cd07d47c7fc03fee86326d4814f776"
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
