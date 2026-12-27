class Mariadb < Formula
  desc "Drop-in replacement for MySQL"
  homepage "https://mariadb.org/"
  url "https://archive.mariadb.org/mariadb-13.1.2/source/mariadb-13.1.2.tar.gz"
  sha256 "097bf3b7692ebbe8106a854af4ada1f4ecb0759c93ebd946b536fe9ef78eaa7a"
  license "GPL-2.0-only"
  revision 1

  livecheck do
    url "https://downloads.mariadb.org/rest-api/mariadb/all-releases/?olderReleases=false"
    strategy :json do |json|
      json["releases"]&.map do |release|
        next if release["status"] != "stable"

        release["release_number"]
      end
    end
  end

  bottle do
    manifest_sha256 "f7c66a734cb27df80505d0ec048b1a9eb7d085bc3779218ee3faa9ede3e48f95"
    sha256 arm64_golden_gate: "8b8f2377eab5ba3fb5ccf5b12167c2eab8fe611730e67acf5f969e2510866873"
    sha256 arm64_tahoe:       "3815ca54ac42c49f3bd86194ad3f15b44c93d21c74691a7d76ff5f460c7f8185"
    sha256 arm64_sequoia:     "eba1a9f8c27b432ba3eb8acef835855c9856ee0ad549867265b8dcd91192874a"
    sha256 arm64_linux:       "fa23327a2f79c2fd412741d20634df412b6e9edcb3a7d6773dba7f9d27dc38a4"
    sha256 x86_64_linux:      "4f3802219f4e2b8d7cc579731e777bfbf9e8fdf69123fe8b143cc033e11227d6"
  end

  depends_on "bison" => :build
  depends_on "cmake" => :build
  depends_on "fmt" => :build
  depends_on "pkgconf" => :build
  depends_on "groonga"
  depends_on "lz4"
  depends_on "lzo"
  depends_on "openssl@4"
  depends_on "pcre2"
  depends_on "xz"
  depends_on "zstd"

  uses_from_macos "bzip2"
  uses_from_macos "krb5"
  uses_from_macos "libedit"
  uses_from_macos "libxcrypt"
  uses_from_macos "libxml2"
  uses_from_macos "ncurses"

  on_macos do
    depends_on "openjdk" => :build
  end

  on_linux do
    depends_on "linux-pam"
    depends_on "zlib-ng-compat"
  end

  conflicts_with "mysql", "percona-server", because: "mariadb, mysql, and percona install the same binaries"

  # Apply open PR to fix issue when using OpenSSL 4. This has been applied by
  # Debian Forky / Ubuntu Stonking since Aug/Sep 2026. MariaDB may end up merging
  # https://github.com/MariaDB/server/pull/5652 instead but it doesn't cleanly apply.
  patch do
    url "https://github.com/MariaDB/server/commit/5ca4ab639ad5f99d74f794b54ba1b4d6182ec2a9.patch?full_index=1"
    sha256 "a0cc83631f63368457f8880626a18bb791409dfe02a672989b94b205c2cefaef"
    type :unofficial
    resolves "https://github.com/MariaDB/server/pull/5029"
  end

  allow_network_access! :test

  def install
    ENV.runtime_cpu_detection

    # Set basedir and ldata so that mysql_install_db can find the server
    # without needing an explicit path to be set. This can still
    # be overridden by calling --basedir= when calling.
    inreplace "scripts/mysql_install_db.sh" do |s|
      s.change_make_var! "basedir", "\"#{prefix}\""
      s.change_make_var! "ldata", "\"#{var}/mariadb\""
    end

    # Avoid overwriting the live config, our own default is installed below
    inreplace "support-files/CMakeLists.txt", "rpm/my.cnf DESTINATION ${INSTALL_SYSCONFDIR}",
                                              "rpm/my.cnf DESTINATION ${INSTALL_DOCDIR}"

    # Use brew groonga
    rm_r "storage/mroonga/vendor/groonga"
    rm_r "extra/wolfssl"
    rm_r "zlib"

    # -DINSTALL_* are relative to prefix
    args = %W[
      -DMYSQL_DATADIR=#{var}/mariadb
      -DINSTALL_INCLUDEDIR=include/mysql
      -DINSTALL_MANDIR=share/man
      -DINSTALL_DOCDIR=share/doc/#{name}
      -DINSTALL_INFODIR=share/info
      -DINSTALL_MYSQLSHAREDIR=share/mysql
      -DWITH_LIBFMT=system
      -DWITH_PCRE=system
      -DWITH_SSL=system
      -DWITH_ZLIB=system
      -DWITH_UNIT_TESTS=OFF
      -DDEFAULT_CHARSET=utf8mb4
      -DDEFAULT_COLLATION=utf8mb4_general_ci
      -DINSTALL_SYSCONFDIR=#{etc}
      -DDEFAULT_SYSCONFDIR=#{etc}/mariadb
      -DCOMPILATION_COMMENT=#{tap.user}
    ]

    if OS.linux?
      args << "-DWITH_NUMA=OFF"
      args << "-DENABLE_DTRACE=NO"
      args << "-DCONNECT_WITH_JDBC=OFF"
    end

    system "cmake", "-S", ".", "-B", "_build", *std_cmake_args, *args
    system "cmake", "--build", "_build"
    system "cmake", "--install", "_build"

    (etc/"mariadb/my.cnf.d").mkpath
    touch etc/"mariadb/my.cnf.d/.homebrew_dont_prune_me"

    # Save space
    rm_r(prefix/"mariadb-test")
    rm_r(prefix/"sql-bench")

    # Link the setup scripts into bin
    bin.install_symlink [
      prefix/"scripts/mariadb-install-db",
      prefix/"scripts/mysql_install_db",
    ]

    # Fix up the control script and link into bin
    inreplace "#{prefix}/support-files/mysql.server", /^(PATH=".*)(")/, "\\1:#{HOMEBREW_PREFIX}/bin\\2"

    bin.install_symlink prefix/"support-files/mysql.server"

    # Fix user variable used by su_kill - Credit: https://stackoverflow.com/questions/59936589
    inreplace "#{prefix}/support-files/mysql.server", /^user='mysql'/, "user=$(whoami)"

    # Move sourced non-executable out of bin into libexec
    libexec.install "#{bin}/wsrep_sst_common"
    # Fix up references to wsrep_sst_common
    %w[
      wsrep_sst_mysqldump
      wsrep_sst_rsync
      wsrep_sst_mariabackup
    ].each do |f|
      inreplace "#{bin}/#{f}", "$(dirname \"$0\")/wsrep_sst_common",
                               "#{libexec}/wsrep_sst_common"
    end

    # Install my.cnf that binds to 127.0.0.1 by default
    (buildpath/"my.cnf").write <<~EOS
      # Default Homebrew MariaDB server config
      [mysqld]
      # Only allow connections from localhost
      bind-address = 127.0.0.1

      # Include *.cnf from the config directory
      !includedir #{etc}/mariadb/my.cnf.d
    EOS
    (etc/"mariadb").install "my.cnf"
  end

  post_install_steps do
    # Stop using the shared data directory and config once they belong to MySQL.
    if_path_exists "mysql/mysql.ibd", base: :var do
      remove "mariadb", base: :var, symlink_target_contains: "var/mysql"
      remove ["mariadb/my.cnf.d/all-interfaces.cnf", "mariadb/my.cnf.d/shared.cnf"], base: :etc
    end
    # Keep using the databases and config of installs that shared them with MySQL.
    # Only a data directory that MariaDB has used contains both of these files.
    unless_path_exists "mariadb", base: :var do
      if_path_exists "mysql/aria_log_control", base: :var do
        if_path_exists "mysql/mysql/user.frm", base: :var do
          symlink "mysql", "mariadb", source_base: :var, target_base: :var
          # They accepted remote connections unless the shared config, read after this one, says otherwise.
          write_file "mariadb/my.cnf.d/all-interfaces.cnf", "[mysqld]\nbind-address = *\n", base: :etc
          if_path_exists "my.cnf", base: :etc do
            symlink "my.cnf", "mariadb/my.cnf.d/shared.cnf", source_base: :etc, target_base: :etc, overwrite: true
          end
        end
      end
    end
    init_data_dir "mariadb", using: :mariadb, base: :var
  end

  def caveats
    <<~EOS
      A "/etc/my.cnf" from another install may interfere with a Homebrew-built
      server starting up correctly.

      MySQL is configured to only allow connections from localhost by default
    EOS
  end

  service do
    run [opt_bin/"mariadbd-safe", "--datadir=#{var}/mariadb"]
    keep_alive true
    working_dir var
  end

  test do
    (testpath/"mysql").mkpath
    (testpath/"tmp").mkpath
    system bin/"mysql_install_db", "--no-defaults", "--user=#{ENV["USER"]}",
      "--basedir=#{prefix}", "--datadir=#{testpath}/mysql", "--tmpdir=#{testpath}/tmp",
      "--auth-root-authentication-method=normal"
    port = free_port
    fork do
      system bin/"mysqld", "--no-defaults", "--user=#{ENV["USER"]}",
        "--datadir=#{testpath}/mysql", "--port=#{port}", "--tmpdir=#{testpath}/tmp"
    end
    sleep 5
    assert_match "information_schema",
      shell_output("#{bin}/mysql --port=#{port} --user=root --password= --execute='show databases;'")
    system bin/"mysqladmin", "--port=#{port}", "--user=root", "--password=", "shutdown"
  end
end
