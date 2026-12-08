class SqliteRsync < Formula
  desc "SQLite remote copy tool"
  homepage "https://www.sqlite.org/"
  url "https://www.sqlite.org/2026/sqlite-src-3550000.zip"
  version "3.55.0"
  sha256 "253298b330bb5c78035db3334610b7aad3f03f92f6079a667ab22d58e3c91a8f"
  license "blessing"

  livecheck do
    formula "sqlite"
  end

  no_autobump! because: :incompatible_version_format

  bottle do
    manifest_sha256 "875d0f14c375cc2f938209b526f8256670cff62f751edcc0e6d9ecd922d0064e"
    sha256               arm64_golden_gate: "89db6131457821379eb7214c33f9108d5290514eca94261d85367c7dd009c4c6"
    sha256               arm64_tahoe:       "832e55e4ba313285ab3f368133c33d8ba49f9c42779510b7a8e46cc341b314d1"
    sha256               arm64_sequoia:     "9c699877382ffde6518927a35b201bd326f503c18edd73eb184f8241cc0889d8"
    sha256 cellar: :any, arm64_linux:       "6e603e4cb981f57b10972139fd974e0064cbf4e0e9eceef78afd00f52453c58e"
    sha256 cellar: :any, x86_64_linux:      "9f54d18c37af351153401a63c32a3f88b8a99f69b421134439ebe11280bb9e69"
  end

  uses_from_macos "tcl-tk" => :build
  uses_from_macos "sqlite" => :test

  deny_network_access!

  def install
    tcl = if OS.mac?
      MacOS.sdk_path/"System/Library/Frameworks/Tcl.framework"
    else
      formula_opt_lib("tcl-tk")
    end

    system "./configure", "--disable-debug",
                          "--with-tcl=#{tcl}",
                          "--prefix=#{prefix}"
    system "make", "sqlite3_rsync"
    bin.install "sqlite3_rsync"
  end

  test do
    dbpath = testpath/"school.sqlite"
    copypath = testpath/"school.copy"
    sqlpath = testpath/"school.sql"
    sqlpath.write <<~SQL
      create table students (name text, age integer);
      insert into students (name, age) values ('Bob', 14);
      insert into students (name, age) values ('Sue', 12);
      insert into students (name, age) values ('Tim', 13);
    SQL
    system "sqlite3 #{dbpath} < #{sqlpath}"
    cp dbpath, copypath

    addpath = testpath/"add.sql"
    addpath.write <<~SQL
      insert into students (name, age) values ('Frank', 15);
      insert into students (name, age) values ('Clare', 11);
    SQL
    system "sqlite3 #{dbpath} < #{addpath}"
    system bin/"sqlite3_rsync", dbpath, copypath
    assert_match "Clare", pipe_output("sqlite3 #{copypath}", "select name from students where age = 11")
  end
end
