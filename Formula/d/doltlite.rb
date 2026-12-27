class Doltlite < Formula
  desc "SQLite fork with Git-style version control via prolly trees"
  homepage "https://github.com/dolthub/doltlite"
  url "https://github.com/dolthub/doltlite/releases/download/v0.51.20/doltlite-autoconf-0.51.20.tar.gz"
  sha256 "9131e383334f77826360ee1d13754e67bb1bb849c12d5e66ba5b31782dfd54a7"
  license all_of: ["Apache-2.0", "blessing"]
  head "https://github.com/dolthub/doltlite.git", branch: "master"

  bottle do
    manifest_sha256 "8fc59c665cdd254b217cffbe568c6b8328172d4cc75ab06227183639e84415a2"
    sha256 cellar: :any, arm64_golden_gate: "0bff57a46f599a640fd032233e6e3c36c6fa115bc70330b16cde0dbccd64b58a"
    sha256 cellar: :any, arm64_tahoe:       "4967bb15522109f121ab85e98f39f9677c10801f48102c28884e70f3b192f45a"
    sha256 cellar: :any, arm64_sequoia:     "d997b82c08c75090ed0cd88c4da372f7f29f1b3e925f68d3b6519e554a311753"
    sha256 cellar: :any, arm64_linux:       "c4702eb9ab2f2d9fe89ac7431b395807087845fcf68e58367a2436fbef30f9cd"
    sha256 cellar: :any, x86_64_linux:      "5249ae86d31ff505b035d2ce7cf812607bab20055e4fc91f05c97e66e5bec3bc"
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
