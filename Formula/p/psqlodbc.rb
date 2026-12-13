class Psqlodbc < Formula
  desc "Official PostgreSQL ODBC driver"
  homepage "https://odbc.postgresql.org"
  url "https://github.com/postgresql-interfaces/psqlodbc/archive/refs/tags/REL-18_00_0009.tar.gz"
  sha256 "4e1260fec82882fb1bc66a473d70fb34efaa80a46a16ca63f0bd26741e5d9e89"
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
    manifest_sha256 "38cbf93bade1073b3c3507dd424eaafaad74d9b701aa0502b96ea41f83f9c834"
    sha256 cellar: :any, arm64_golden_gate: "868134c7a995baadac63170d66eb153a8b8cc7a77014a3d91af627432d22ed14"
    sha256 cellar: :any, arm64_tahoe:       "01dd3f85e0fd04898f13b47b7eb3eb5ed0c5173f4a47a7e3b5961d2cf2a16407"
    sha256 cellar: :any, arm64_sequoia:     "43a5748cf3f49fe054b9e201b8bfb49f7dd055b302b4ff601e048af28412e76e"
    sha256 cellar: :any, arm64_linux:       "702ec74bf87caf91dd1219a19182099b7f6cdccdc5ee9a9310271699ba52925d"
    sha256 cellar: :any, x86_64_linux:      "9ca50ec8bd528362f547ca959ee98520d20ff725b16f7de0a64d7ba693df5da0"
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
