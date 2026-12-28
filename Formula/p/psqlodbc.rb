class Psqlodbc < Formula
  desc "Official PostgreSQL ODBC driver"
  homepage "https://odbc.postgresql.org"
  url "https://github.com/postgresql-interfaces/psqlodbc/archive/refs/tags/REL-18_00_0010.tar.gz"
  sha256 "474f95c8a2bc306e770f54af3cf1e7a3de1c73023a4b8543b99a8c0eb55b931f"
  license "LGPL-2.0-or-later"
  head "https://github.com/postgresql-interfaces/psqlodbc.git", branch: "main"

  livecheck do
    url :stable
    regex(/^REL[._-]?v?(\d+(?:[._]\d+)+)$/i)
    strategy :git do |tags, regex|
      tags.filter_map { |tag| tag[regex, 1]&.tr("_", ".") }
    end
  end

  bottle do
    manifest_sha256 "8394aa8619eb743b8c371e13bef8dfb84d6b75bc77ebe3a11675a2027963cfef"
    sha256 cellar: :any, arm64_golden_gate: "f9fab4ec28d6e24ec82ba8dbd0faa4a6329db351a7f4b337599e32ab41ba4ddb"
    sha256 cellar: :any, arm64_tahoe:       "9f8cc115674c394ab21a4a537653cc7217eec0741ac4336a8dc4a82a80899c9f"
    sha256 cellar: :any, arm64_sequoia:     "ecdab3138b129928e878406f0828edcc03614fb204f46285d0862afe437653f4"
    sha256 cellar: :any, arm64_linux:       "c6c22280eaaa8dd02b6dde8a2b0987e17d011bed22449e310387c251d1643c89"
    sha256 cellar: :any, x86_64_linux:      "b56a4474faa52bb574ff228286d21e4fec0217dfedc3fd9026dcf49b16a7d925"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build
  depends_on "libpq"
  depends_on "unixodbc"

  deny_network_access!

  def install
    system "./bootstrap"
    system "./configure", "--prefix=#{prefix}",
                          "--with-unixodbc=#{formula_opt_prefix("unixodbc")}"
    system "make"
    system "make", "install"
  end

  test do
    output = shell_output("#{formula_opt_bin("unixodbc")}/dltest #{lib}/psqlodbcw.so")
    assert_equal "SUCCESS: Loaded #{lib}/psqlodbcw.so\n", output
  end
end
