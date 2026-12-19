class Sqlite < Formula
  desc "Command-line interface for SQLite"
  homepage "https://sqlite.org/index.html"
  url "https://www.sqlite.org/2026/sqlite-autoconf-3550000.tar.gz"
  version "3.55.0"
  sha256 "1d9c4569215c99f8e8e1c4a8aa405a89105de45bb1ce010a6bfba9dfa74049e8"
  license "blessing"
  revision 1
  compatibility_version 1

  livecheck do
    url :homepage
    regex(%r{href=.*?releaselog/v?(\d+(?:[._]\d+)+)\.html}i)
    strategy :page_match do |page, regex|
      page.scan(regex).map { |match| match&.first&.tr("_", ".") }
    end
  end

  no_autobump! because: :incompatible_version_format

  bottle do
    manifest_sha256 "1477fb60dbd97242acbf93d88a5f1e4c436cd543175337b03b4390285c11a07f"
    sha256 cellar: :any, arm64_golden_gate: "bab3c73ad657dc64c76051ea27eb19f6c6aa9e6b763832ff9322aa8e64a777d5"
    sha256 cellar: :any, arm64_tahoe:       "3c13e427ca0bff27f0a19946019f2428a94a0ad7bf334962019903279c9d997b"
    sha256 cellar: :any, arm64_sequoia:     "886d8e4d904b3620857849082953f230e2851320c973516fa1e3343738c18b81"
    sha256 cellar: :any, arm64_linux:       "95d4ea88593b56b465fdd79442357ddb3622bf1ee2833d349482329ec9988b84"
    sha256 cellar: :any, x86_64_linux:      "bad72cdd0ca70ca3a15cfab908c4f0475e87831b0e6bcc6f5ea4306dcc2bf100"
  end

  keg_only :provided_by_macos

  depends_on "readline"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  # Backport https://github.com/sqlite/sqlite/commit/3504ed01978e059f6cdc1610d91e6ce77b59cd2b
  # The release tarball contains the amalgamated sqlite3.c.
  patch :DATA

  deny_network_access!

  def install
    # Remove unused zlib linkage from libsqlite
    ENV.append "LDFLAGS", "-Wl,-dead_strip_dylibs" if OS.mac?

    # Default value of MAX_VARIABLE_NUMBER is 999 which is too low for many
    # applications. Set to 250000 (Same value used in Debian and Ubuntu).
    ENV.append "CPPFLAGS", %w[
      -DSQLITE_ENABLE_API_ARMOR=1
      -DSQLITE_ENABLE_COLUMN_METADATA=1
      -DSQLITE_ENABLE_DBSTAT_VTAB=1
      -DSQLITE_ENABLE_FTS3=1
      -DSQLITE_ENABLE_FTS3_PARENTHESIS=1
      -DSQLITE_ENABLE_FTS5=1
      -DSQLITE_ENABLE_GEOPOLY=1
      -DSQLITE_ENABLE_JSON1=1
      -DSQLITE_ENABLE_MEMORY_MANAGEMENT=1
      -DSQLITE_ENABLE_RTREE=1
      -DSQLITE_ENABLE_STAT4=1
      -DSQLITE_ENABLE_UNLOCK_NOTIFY=1
      -DSQLITE_MAX_VARIABLE_NUMBER=250000
      -DSQLITE_USE_URI=1
    ].join(" ")

    args = [
      "--disable-static-shell",
      "--enable-readline",
      "--disable-editline",
      "--enable-session",
      "--with-readline-cflags=-I#{formula_opt_include("readline")}",
      "--with-readline-ldflags=-L#{formula_opt_lib("readline")} -lreadline",
    ]
    args << "--soname=legacy" if OS.linux?

    system "./configure", *args, *std_configure_args
    ENV.deparallelize
    system "make", "install"

    # Avoid rebuilds of dependants that hardcode this path.
    inreplace lib/"pkgconfig/sqlite3.pc", prefix, opt_prefix
  end

  test do
    school = <<~SQL
      create table students (name text, age integer);
      insert into students (name, age) values ('Bob', 14);
      insert into students (name, age) values ('Sue', 12);
      insert into students (name, age) values ('Tim', 13);
      select name from students order by age asc;
    SQL

    names = pipe_output(bin/"sqlite3", school, 0).strip.split("\n")
    assert_equal %w[Sue Tim Bob], names

    fts = <<~SQL
      create virtual table docs using fts5(content);
      insert into docs values ('Homebrew security');
      select highlight(docs, 0, '[', ']') from docs where docs match 'Homebrew';
    SQL
    assert_equal "[Homebrew] security", pipe_output(bin/"sqlite3", fts, 0).strip
  end
end

__END__
--- a/sqlite3.c
+++ b/sqlite3.c
@@ -270187,7 +270187,11 @@
   iCsrId = sqlite3_value_int64(argv[0]);

   pCsr = fts5CursorFromCsrid(pAux->pGlobal, iCsrId);
-  if( pCsr==0 || (pCsr->ePlan==0 || pCsr->ePlan==FTS5_PLAN_SPECIAL) ){
+  if( pCsr==0
+   || pCsr->ePlan==0
+   || pCsr->ePlan==FTS5_PLAN_SPECIAL
+   || CsrFlagTest(pCsr, FTS5CSR_EOF)
+  ){
     fts5ResultError(context, "no such cursor: %lld", iCsrId);
   }else{
     sqlite3_vtab *pTab = pCsr->base.pVtab;
