class Sqlcipher < Formula
  desc "SQLite extension providing 256-bit AES encryption"
  homepage "https://www.zetetic.net/sqlcipher/"
  url "https://github.com/sqlcipher/sqlcipher/archive/refs/tags/v4.22.0.tar.gz"
  sha256 "da37fa00352b7f95fbea49edbe564bceb6279ba780fe011caf6c3bf4d9807089"
  license all_of: ["BSD-3-Clause", "blessing"]
  compatibility_version 1
  head "https://github.com/sqlcipher/sqlcipher.git", branch: "master"

  bottle do
    manifest_sha256 "84e3404d880d684a78220e0d21ff2a9313314147c250f620146c60f98db086eb"
    sha256 cellar: :any, arm64_golden_gate: "b87ef8b0e382a94d5d01222190b9e7c6027b366ad0ff0f76ffa27165b8983e7f"
    sha256 cellar: :any, arm64_tahoe:       "61a2d15eb26eed62cb08db9347360f8c48e1b2e677baef00059b22295a022e32"
    sha256 cellar: :any, arm64_sequoia:     "c32ebb50b1e3303ede7763c246da1cbf95b0b166d47484916c48995e9e612c1a"
    sha256 cellar: :any, arm64_linux:       "e7a252568ebf49465a159d6da472ce72f4f10f08e7ceb99418dbc08447d68d32"
    sha256 cellar: :any, x86_64_linux:      "1cf42221ccfddcb2a68ed57d5a7a5b659294d1d642dac813bdb1edd6464f2d15"
  end

  depends_on "openssl@4"

  # Build scripts require tclsh. `--disable-tcl` only skips building extension
  uses_from_macos "tcl-tk" => :build
  uses_from_macos "sqlite" => :test # check for conflicts on Linux

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    # Build with full-text search enabled
    cflags = %w[
      -DSQLITE_HAS_CODEC
      -DSQLITE_ENABLE_JSON1
      -DSQLITE_ENABLE_FTS3
      -DSQLITE_ENABLE_FTS3_PARENTHESIS
      -DSQLITE_ENABLE_FTS5
      -DSQLITE_ENABLE_COLUMN_METADATA
      -DSQLITE_EXTRA_INIT=sqlcipher_extra_init
      -DSQLITE_EXTRA_SHUTDOWN=sqlcipher_extra_shutdown
    ].join(" ")

    args = %W[
      --disable-tcl
      --dll-basename=libsqlcipher
      --enable-load-extension
      --includedir=#{include}/sqlcipher
      --prefix=#{prefix}
      --with-tempstore=yes
      CFLAGS=#{cflags}
      LDFLAGS=-lcrypto
    ]

    system "./configure", *args
    system "make"
    # Work around "install: mkdir .../lib: File exists"
    ENV.deparallelize { system "make", "install" }

    # Modify file names to avoid conflicting with sqlite. Similar to
    # * Debian  - https://salsa.debian.org/debian/sqlcipher/-/blob/master/debian/rules
    # * Liguros - https://gitlab.com/liguros/liguros-repo/-/blob/develop/dev-db/sqlcipher/sqlcipher-4.12.0.ebuild
    # * OpenBSD - https://codeberg.org/OpenBSD/ports/src/branch/master/databases/sqlcipher/Makefile
    [
      bin/"sqlite3",
      man1/"sqlite3.1",
      lib/"pkgconfig/sqlite3.pc",
      lib/"libsqlite3.a",
      lib/shared_library("libsqlcipher"),
      *lib.glob(shared_library("libsqlite3", "*")),
    ].each do |path|
      basename = path.basename.sub("sqlite3", "sqlcipher")
      if path.symlink?
        source = path.readlink.sub("sqlite3", "sqlcipher")
        rm(path)
        path.dirname.install_symlink source => basename
      else
        path.dirname.install path => basename
      end
    end
    inreplace lib/"pkgconfig/sqlcipher.pc", "-lsqlite3", "-lsqlcipher"
  end

  test do
    school = <<~SQL
      create table students (name text, age integer);
      insert into students (name, age) values ('Bob', 14);
      insert into students (name, age) values ('Sue', 12);
      insert into students (name, age) values ('Tim', json_extract('{"age": 13}', '$.age'));
      select name from students order by age asc;
    SQL

    names = pipe_output(bin/"sqlcipher", school, 0).strip.split("\n")
    assert_equal %w[Sue Tim Bob], names
  end
end
