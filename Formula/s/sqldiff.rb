class Sqldiff < Formula
  desc "Displays the differences between SQLite databases"
  homepage "https://www.sqlite.org/sqldiff.html"
  url "https://www.sqlite.org/2026/sqlite-src-3550000.zip"
  version "3.55.0"
  sha256 "253298b330bb5c78035db3334610b7aad3f03f92f6079a667ab22d58e3c91a8f"
  license "blessing"

  livecheck do
    formula "sqlite"
  end

  no_autobump! because: :incompatible_version_format

  bottle do
    manifest_sha256 "e4bfc9e004609de93914a45c0334c777d07aa386b31acba39ad929cb75f4ee64"
    sha256 cellar: :any, arm64_golden_gate: "50acfa331f436133b9d17574719b746e507fc87009263736c07ebcee1efea553"
    sha256 cellar: :any, arm64_tahoe:       "ca0e3fc4dfdb2931e6a86072101412fddf28db03b28aca894b2fe33b4372074e"
    sha256 cellar: :any, arm64_sequoia:     "2fd419b0197d8f291a54f2dbaf7464a8bc702c82b64437f78ca66adb85774e12"
    sha256 cellar: :any, arm64_linux:       "b290bbed04839ec1ea42e80025b4d0a9eefb1a5de96bcbca57281651c3e5a774"
    sha256 cellar: :any, x86_64_linux:      "b41d378322aa56d9ae1a40dc8cf4e8b95a8c1d9180c66dee34f47fe387107743"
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
