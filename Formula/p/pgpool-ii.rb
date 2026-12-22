class PgpoolIi < Formula
  desc "PostgreSQL connection pool server"
  homepage "https://www.pgpool.net/mediawiki/index.php/Main_Page"
  url "https://www.pgpool.net/source/pgpool-II-4.8.0.tar.gz"
  sha256 "e8e600eba39b08eee8331a2f1f040a45da9d3b90fd9c01d76d36e5498f795395"
  license all_of: ["HPND", "ISC"] # ISC is only for src/utils/strlcpy.c

  livecheck do
    url "https://www.pgpool.net/download/source/"
    regex(/href=.*?pgpool-II[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "36628e37c12b7362334880987bef16b9d69b84a5710d0b4b3408d86876d4334a"
    sha256 arm64_golden_gate: "40c5a7e185b834c8f7709948f9c7650cfba6f7aa13bdf7447665d31fea5618e6"
    sha256 arm64_tahoe:       "6cba31c73ce5ddd017531ad0c54227f214c8758b48a05c2f29eb635e7cd6d89e"
    sha256 arm64_sequoia:     "c0783f33420a713685e2818e15bb839d6d293289a2d619927abd48b3802c73ea"
    sha256 arm64_linux:       "e0f96cbd70aadc0cda028ae9695aeef5f9ae49304c8d5fc7295078ae6f43a421"
    sha256 x86_64_linux:      "ba59e926bba7760581233cf70a5756907b630c10766cb877f91b341e211fbde1"
  end

  depends_on "libmemcached"
  depends_on "libpq"

  uses_from_macos "libxcrypt"

  deny_network_access!

  def install
    if OS.mac?
      # Work around old libtool's macOS 11+ version detection:
      # https://gcc.gnu.org/bugzilla/show_bug.cgi?id=97865
      inreplace "configure", "$wl-flat_namespace $wl-undefined ${wl}suppress",
                "$wl-undefined ${wl}dynamic_lookup"
    end

    # Workaround for use of `strchrnul`, which is not available on macOS
    inreplace "src/utils/pool_process_reporting.c",
              "*(strchrnul(status[i].value, '\\n')) = '\\0';",
              "char *p = strchr(status[i].value, '\\n');\nif (p) *p = '\\\\0';"

    system "./configure", "--sysconfdir=#{etc}",
                          "--with-memcached=#{formula_opt_include("libmemcached")}",
                          *std_configure_args
    system "make", "install"

    # Install conf file with low enough memory limits for default `memqcache_method = 'shmem'`
    inreplace etc/"pgpool.conf.sample" do |s|
      s.gsub! "#pid_file_name = '/var/run/pgpool/pgpool.pid'", "pid_file_name = '#{var}/pgpool-ii/pgpool.pid'"
      s.gsub! "#log_directory = '/tmp/pgpool_logs'", "logdir = '#{var}/pgpool_logs'"
      s.gsub! "#memqcache_total_size = 64MB", "memqcache_total_size = 1MB"
      s.gsub! "#memqcache_max_num_cache = 1000000", "memqcache_max_num_cache = 1000"
    end
    etc.install etc/"pgpool.conf.sample" => "pgpool.conf"

    (var/"pgpool-ii").mkpath
  end

  service do
    run [opt_bin/"pgpool", "-nf", etc/"pgpool.conf"]
    keep_alive true
    log_path var/"log/pgpool-ii.log"
    error_log_path var/"log/pgpool-ii.log"
  end

  test do
    cp etc/"pgpool.conf", testpath/"pgpool.conf"
    system bin/"pg_md5", "--md5auth", "pool_passwd", "--config-file", "pgpool.conf"
  end
end
