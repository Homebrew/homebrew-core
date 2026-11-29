class Psqlodbc < Formula
  desc "Official PostgreSQL ODBC driver"
  homepage "https://odbc.postgresql.org"
  url "https://github.com/postgresql-interfaces/psqlodbc/archive/refs/tags/REL-18_00_0008.tar.gz"
  sha256 "bcaf584fef6adeaf6dc4a50a2b8bf58efb56ed09836934982b7e09274832a2a9"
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
    manifest_sha256 "94537efac0054858645a339459306a2485f88d71d34c0e5d60e0a0ef6620c8f3"
    sha256 cellar: :any, arm64_golden_gate: "0229a7369860bdafd282a6f2bebbca817c947447bce8060ddf980c268197d94f"
    sha256 cellar: :any, arm64_tahoe:       "9fb63f60ba4f9af3bd36de0aadf13614d248ef628d7452ac37e206dc8f36c048"
    sha256 cellar: :any, arm64_sequoia:     "e5c589b5189e4ff7038c026bcc6055d30f01cdd6d5be51a733cc704150e05c50"
    sha256 cellar: :any, arm64_linux:       "d0303274839ed540c1348567f11e4ad4d0b705adebad38b96f09e61624000ec6"
    sha256 cellar: :any, x86_64_linux:      "b955ac434aef3f1be272a8b0ac99f05d0a815cbb0f1d8684a2a3d490a8da0bc7"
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
