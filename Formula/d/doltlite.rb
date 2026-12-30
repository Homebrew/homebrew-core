class Doltlite < Formula
  desc "SQLite fork with Git-style version control via prolly trees"
  homepage "https://github.com/dolthub/doltlite"
  url "https://github.com/dolthub/doltlite/releases/download/v0.51.21/doltlite-autoconf-0.51.21.tar.gz"
  sha256 "de22977edcc9253ae67d09be839cb4071c9a9855b61e211c466f047cb3b69aac"
  license all_of: ["Apache-2.0", "blessing"]
  head "https://github.com/dolthub/doltlite.git", branch: "master"

  bottle do
    manifest_sha256 "0858fdb88e7d5a0daf7ce6fac51663f9e2899c6d0a18b7f6a55933f5f8e97c44"
    sha256 cellar: :any, arm64_golden_gate: "3f7a4fed6582dc69fb6bbe8e53281d5c2240cbf4be7cca732701fc925749f94a"
    sha256 cellar: :any, arm64_tahoe:       "eb62efe9d76129cd0caadb934d27416e4fac81145a6867369905cfdb4aafd5b3"
    sha256 cellar: :any, arm64_sequoia:     "714a44d2d0864054c1fc9c5b1fc39fdcaf2bc04930ebe0db69a4fffd3e005109"
    sha256 cellar: :any, arm64_linux:       "d7507e1c637bfa0f9aafb81cdd3fb3bfdba481de026d1fc3f867857d2609343b"
    sha256 cellar: :any, x86_64_linux:      "c9bc2335f7a67198ecc0f548b914f1208b20e78217c757632d2689b2fd1c6631"
  end

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    system "./configure", *std_configure_args
    system "make", "doltlite", "doltlite-remotesrv", "doltlite-lib"
    # `make install` would also install `libsqlite3`, `sqlite3.h` and `sqlite3.1` from `sqlite`
    system "make", "install-shell-0", "install-doltlite-lib", "install-doltlite-headers"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/doltlite :memory: 'SELECT dolt_version();'")

    (testpath/"hello.c").write <<~'C'
      #include <stdio.h>
      #include "doltlite.h"
      int main(void) {
        sqlite3 *db;
        if (sqlite3_open(":memory:", &db) != SQLITE_OK) return 1;
        sqlite3_close(db);
        printf("ok\n");
        return 0;
      }
    C

    system ENV.cc, "hello.c", "-I#{include}", "-L#{lib}", "-ldoltlite", "-o", "hello"
    assert_equal "ok", shell_output("./hello").chomp
  end
end
