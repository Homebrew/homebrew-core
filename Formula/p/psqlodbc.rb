class Psqlodbc < Formula
  desc "Official PostgreSQL ODBC driver"
  homepage "https://odbc.postgresql.org"
  url "https://github.com/postgresql-interfaces/psqlodbc/archive/refs/tags/REL-18_00_0011.tar.gz"
  sha256 "5ade8e3b7cbc3b337da127a3318b159dc26a82b732a449092c1af5d2a2eb71c0"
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
    manifest_sha256 "6cecd604269e0c4f1090ce80a62e24c7ff896608216786bd3497f3bc99574eeb"
    sha256 cellar: :any, arm64_golden_gate: "a2f8df314d92ce54cd5f655571d79b8e6ffd2b3657638992d9426edeb510ce5f"
    sha256 cellar: :any, arm64_tahoe:       "da401ea67447aaaf35c6aaaa8a16c799cbaa8f50129e452e91517e82e99327d6"
    sha256 cellar: :any, arm64_sequoia:     "53f691b16be143edbc55f4f82bdfb92c196615771ca86bf7de9ff18620e60a38"
    sha256 cellar: :any, arm64_linux:       "1166b9b7800946d8c5ae95a5347308bb038bd1a25874938014e55273e8d60997"
    sha256 cellar: :any, x86_64_linux:      "5e497c7733914feddac2c81a66bb38f706b520500aefb1b3cfad4a3dc090dff3"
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
