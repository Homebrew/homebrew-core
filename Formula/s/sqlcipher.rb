class Sqlcipher < Formula
  desc "SQLite extension providing 256-bit AES encryption"
  homepage "https://www.zetetic.net/sqlcipher/"
  url "https://github.com/sqlcipher/sqlcipher/archive/refs/tags/v4.21.0.tar.gz"
  sha256 "d5dbdde14020dcfaf30467b76481d3ea69abfd587197ada3faa56da85749895e"
  license all_of: ["BSD-3-Clause", "blessing"]
  compatibility_version 1
  head "https://github.com/sqlcipher/sqlcipher.git", branch: "master"

  bottle do
    manifest_sha256 "1f365aa9bd6b9155ea22e94aa2e51e70f2db76bf9398aed74e06725ebd7b57bd"
    sha256 cellar: :any, arm64_golden_gate: "cfba7d367502ba620aec152904a7101c4a685fbc9bf39948ca1517e6bcb02c1c"
    sha256 cellar: :any, arm64_tahoe:       "fbbcb00d7a1f773ed373d0a0d28f7a05fe77020f8258275945e497f6319f03e0"
    sha256 cellar: :any, arm64_sequoia:     "33156bdaa45834f8a34dcfc2808987f743c101ef3dcf8997e13fdceebfd4c9dd"
    sha256 cellar: :any, arm64_linux:       "0d431258417dfe5b68d502e2df851c57a81b53d8b4ba54b7a702f3624cebc969"
    sha256 cellar: :any, x86_64_linux:      "d32ef1c51cabba15d77040e8ec6ed5c6fb5e252daf6e4fe430688509918a6b8a"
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
