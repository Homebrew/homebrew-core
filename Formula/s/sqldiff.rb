class Sqldiff < Formula
  desc "Displays the differences between SQLite databases"
  homepage "https://www.sqlite.org/sqldiff.html"
  url "https://www.sqlite.org/2026/sqlite-src-3540100.zip"
  version "3.54.1"
  sha256 "387e7f6cad4797b17848c07d453dc6606917bb356a6cfe5a3abafd38c240c71b"
  license "blessing"

  livecheck do
    formula "sqlite"
  end

  no_autobump! because: :incompatible_version_format

  bottle do
    manifest_sha256 "eb686251d771817119a2f7716b1f2a107d3fd2a004be29ee122c91ab19422d65"
    sha256 cellar: :any, arm64_golden_gate: "11d4ef987a5d0c4fca47c5b46cbd2359d44ea0f9f9ffb0dc2c0b7da34a629f5a"
    sha256 cellar: :any, arm64_tahoe:       "04b40812624925edba8a9d7bfc847dab6c563218e3788f2c8bd2c74be1a4b351"
    sha256 cellar: :any, arm64_sequoia:     "bcff52a7d419c1c82a5e1df688340285cf6f5f863ced5be5f39e2f42cbe14185"
    sha256 cellar: :any, arm64_linux:       "d3a86d36f753b0b3fccb335c5f58060a3545870b5a0d8af020850bb0ffe8feea"
    sha256 cellar: :any, x86_64_linux:      "83a3951fe62a42797c3e986cb808861ec50cf6b5a58728c67ff502ec75804afc"
  end

  depends_on "sqlite"

  deny_network_access!

  def install
    # Override libsqlite3.DLL as Homebrew-specific workaround to split build across formulae
    system "./configure", "--disable-debug", "--dynlink-tools", "--prefix=#{prefix}"
    system "make", "sqldiff", "libsqlite3.DLL="
    bin.install "sqldiff"
  end

  test do
    dbpath = testpath/"test.sqlite"
    dbpath_old = testpath/"test-old.sqlite"
    create_sql = <<~SQL
      CREATE TABLE students (name text, age integer);
      INSERT INTO students(rowid,name,age) VALUES(1,'Bob',14);
    SQL
    insert_sql = <<~SQL
      INSERT INTO students(rowid,name,age) VALUES(2,'Sue',12);
      INSERT INTO students(rowid,name,age) VALUES(3,'Tim',13);
    SQL

    pipe_output("sqlite3 #{dbpath}", create_sql, 0)
    cp dbpath, dbpath_old
    pipe_output("sqlite3 #{dbpath}", insert_sql, 0)

    assert_equal insert_sql, shell_output("#{bin}/sqldiff #{dbpath_old} #{dbpath}")
    assert_equal "students: 0 changes, 0 inserts, 0 deletes, 3 unchanged",
                 shell_output("#{bin}/sqldiff --summary #{dbpath} #{dbpath}").strip
  end
end
