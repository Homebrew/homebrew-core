class PgpoolIi < Formula
  desc "PostgreSQL connection pool server"
  homepage "https://www.pgpool.net/mediawiki/index.php/Main_Page"
  url "https://www.pgpool.net/source/pgpool-II-4.7.4.tar.gz"
  sha256 "72de1c034332c70de29a10c43100031798864c418f5a33160919cb65e2695d9e"
  license all_of: ["HPND", "ISC"] # ISC is only for src/utils/strlcpy.c

  livecheck do
    url "https://www.pgpool.net/download/source/"
    regex(/href=.*?pgpool-II[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "f2ec02924029135a6c108aecafc8459a1a98f465486df80ea621e8677bb2208c"
    sha256 arm64_golden_gate: "41697c9880a4fdd55ae088febbe927d983a93740989ad332dcaba4f94cccc18e"
    sha256 arm64_tahoe:       "7c8537709e86937ce5678e2916a1db4fa089bc2347e5b4a487e608866592c5d0"
    sha256 arm64_sequoia:     "0b15fa4a956f4b5e74507da81bdb868feff7d06dc03b45b0147717f3c50397f8"
    sha256 arm64_linux:       "c07ee95f159fa8b5e9f8cc65a16b37ea60b9fdbff7fc5933991db3e6aa9e72e3"
    sha256 x86_64_linux:      "cd208736bdd8cb8f846d2db4a4e54e002bac1b02b47810503eb0dc30d20d57de"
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
