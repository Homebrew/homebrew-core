class SqliteAnalyzer < Formula
  desc "Analyze how space is allocated inside an SQLite file"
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
    manifest_sha256 "d29785724bf82b4022e4b6c42207eed9e4164d0961d603dde292c1bba33bc12a"
    sha256 cellar: :any, arm64_golden_gate: "ca389caf8458cd6a50a56b56a829a3871242c4e37b7463ce489dfbba4f808e9f"
    sha256 cellar: :any, arm64_tahoe:       "0d5f9761dd6705cde4380f0e5d958cf5a2d62918ae8cdcb77fa23613928ae72f"
    sha256 cellar: :any, arm64_sequoia:     "2cf9f10bb03b2c3df8b7a4cfea632d622d70092b388d9c1dc8b9004f7f7dff60"
    sha256 cellar: :any, arm64_linux:       "53d9f350d2e92264a0d00e68870076d8775ac9d9a8a9e56fe599c4c26b0e8c75"
    sha256 cellar: :any, x86_64_linux:      "4d8e4ca0c444fa646022f03a2d5d88640a2357f6b7d69906c6c896a83c122eab"
  end

  deprecate! date: "2026-10-17", because: :deprecated_upstream

  disable! date: "2027-10-17", because: :deprecated_upstream

  depends_on "tcl-tk"

  uses_from_macos "sqlite" => :test

  on_macos do
    depends_on "libtommath"
  end

  # https://sqlite.org/draft/sqlanalyze.html

  deny_network_access!

  def install
    system "./configure", "--with-tcl=#{formula_opt_lib("tcl-tk")}", *std_configure_args
    system "make", "sqlite3_analyzer"
    bin.install "sqlite3_analyzer"
  end

  test do
    dbpath = testpath/"school.sqlite"
    sqlpath = testpath/"school.sql"
    sqlpath.write <<~SQL
      create table students (name text, age integer);
      insert into students (name, age) values ('Bob', 14);
      insert into students (name, age) values ('Sue', 12);
      insert into students (name, age) values ('Tim', 13);
    SQL
    system "sqlite3 #{dbpath} < #{sqlpath}"
    system bin/"sqlite3_analyzer", dbpath
  end
end
