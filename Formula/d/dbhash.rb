class Dbhash < Formula
  desc "Computes the SHA1 hash of schema and content of a SQLite database"
  homepage "https://www.sqlite.org/dbhash.html"
  url "https://www.sqlite.org/2026/sqlite-src-3550000.zip"
  version "3.55.0"
  sha256 "253298b330bb5c78035db3334610b7aad3f03f92f6079a667ab22d58e3c91a8f"
  license "blessing"

  livecheck do
    formula "sqlite"
  end

  no_autobump! because: :incompatible_version_format

  bottle do
    manifest_sha256 "5ef5ef6ac25fd75a1219a5ab3afe0ec85864ef7983ea3127b09d88df2870567e"
    sha256 cellar: :any, arm64_golden_gate: "8b8c3efa5410ea2cc875ec0bbdb6b04e5b8856103154268eefab6899a1b9b520"
    sha256 cellar: :any, arm64_tahoe:       "d9f1732f22d74076ac7bdd4d93b7083d33fcf993fd8e35bfc4e87c93c097d213"
    sha256 cellar: :any, arm64_sequoia:     "4a1e747f7bf11006f263a0a3cba0a46b1bcf999f183804657c63d80ee9460427"
    sha256 cellar: :any, arm64_linux:       "383d9a53b4ef0bfd8907157e8c4db9a3e88b77ac3a85f7b5e78e9d055e2bc3b9"
    sha256 cellar: :any, x86_64_linux:      "008896686cb6ce661bf0987d4dfd91e22ecb7f4723cf703f1bd8cba28c474153"
  end

  uses_from_macos "tcl-tk" => :build
  uses_from_macos "sqlite" => :test

  deny_network_access!

  def install
    system "./configure", "--disable-debug", "--prefix=#{prefix}"
    system "make", "dbhash"
    bin.install "dbhash"
  end

  test do
    dbpath = testpath/"test.sqlite"
    sqlpath = testpath/"test.sql"
    sqlpath.write "create table test (name text);"
    system "sqlite3 #{dbpath} < #{sqlpath}"
    assert_equal "b6113e0ce62c5f5ca5c9f229393345ce812b7309",
                 shell_output("#{bin}/dbhash #{dbpath}").strip.split.first
  end
end
