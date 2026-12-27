class Tdb < Formula
  desc "Trivial DataBase, by the Samba project"
  homepage "https://tdb.samba.org/"
  url "https://www.samba.org/ftp/tdb/tdb-1.4.16.tar.gz"
  sha256 "2e0482c4c8578f0b740bff6b849dbe8a0c79e601edbf4f8fe25f2bee58b98ec8"
  license all_of: [
    "LGPL-3.0-or-later",
    "GPL-3.0-or-later", # tools/
  ]
  compatibility_version 1

  livecheck do
    url "https://www.samba.org/ftp/tdb/"
    regex(/href=.*?tdb[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "27c95d9c409bce91c265aa0c9f962d88707461ba682b2b092bf83d457d8b52cb"
    sha256 cellar: :any, arm64_golden_gate: "aea5c1bc9203b976b11c0a049cd79560c27c7ea6210221606ecc2f4ff02a019d"
    sha256 cellar: :any, arm64_tahoe:       "1df9f195ce317ec2fe261109407407645c32c99225334300a077aea3683f4226"
    sha256 cellar: :any, arm64_sequoia:     "14b22bf5417901d71600a6e93f66fdb1cabc3b654ec44285ae7384f73ca9cf8b"
    sha256 cellar: :any, arm64_linux:       "2fd02b8b5a9366bfc7699f4f7eac09f346f7bdca95960a01b261c8b20ac623fc"
    sha256 cellar: :any, x86_64_linux:      "e24f2aa46dd8ba617903fb6e56d49e4c2b4a2f06ee1086095a13fcea991af9b7"
  end

  uses_from_macos "python" => :build

  conflicts_with "jena", because: "both install `tdbbackup`, `tdbdump` binaries"

  # Give macOS libraries `@rpath` install names so installed files don't reference the build tree
  patch do
    url "https://gitlab.com/samba-team/samba/-/commit/0da9389015101a855f4230a340165347f3f7b99c.diff"
    sha256 "089018252c79648a6e8227b5e05c2c859a211a60f1b30b0333606256e1e7f68d"
    type :unofficial
    resolves "https://gitlab.com/samba-team/samba/-/merge_requests/4729"
  end

  deny_network_access!

  def install
    args = %W[
      --bundled-libraries=NONE
      --disable-python
      --prefix=#{prefix}
    ]
    # macOS needs an install RPATH to resolve the patched `@rpath` install names
    args << "--disable-rpath" if OS.linux?

    system "./configure", *args
    system "make", "install"
  end

  test do
    testdb = "test-db.tdb"

    # database creation
    pipe_output("#{bin}/tdbtool", "create #{testdb}\ninsert foo bar\n", 0)
    assert_path_exists testpath/testdb
    assert_match "Database integrity is OK and has 1 records.", pipe_output("#{bin}/tdbtool #{testdb}", "check\n")
    assert_match "key 3 bytes: foo", pipe_output("#{bin}/tdbtool #{testdb}", "keys\n")
  end
end
