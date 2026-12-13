class Doltlite < Formula
  desc "SQLite fork with Git-style version control via prolly trees"
  homepage "https://github.com/dolthub/doltlite"
  url "https://github.com/dolthub/doltlite/releases/download/v0.51.19/doltlite-autoconf-0.51.19.tar.gz"
  sha256 "e4eff0d832338d3d5243927cebe679b286207cac00aab9eb270127dc39e112f9"
  license all_of: ["Apache-2.0", "blessing"]
  head "https://github.com/dolthub/doltlite.git", branch: "master"

  bottle do
    manifest_sha256 "5c9ac9c81808afe7a7ad6fd932ce103d99d09183369efdf0a569e5f9eb1a6901"
    sha256 cellar: :any, arm64_golden_gate: "8bbde2f19f4ab17b7f0f7d3805c5c8f4dccfe85d94c7e2bf7a992f35233ee413"
    sha256 cellar: :any, arm64_tahoe:       "6627c7ddad38b7436382f5260cd534fb65591d3656a6a336ddeb52525b5f5942"
    sha256 cellar: :any, arm64_sequoia:     "6743b1984bc00c2d9d9b54112e0891c4f962fdaa6e999f016e24b6f6e6f461b0"
    sha256 cellar: :any, arm64_linux:       "fcc0d10c0394201bd03bd5491ce0d652b26909cec6549dab7dc6e884dc5c2736"
    sha256 cellar: :any, x86_64_linux:      "f671bec08b8179159cebcec452b9cd991cfdcdff2ab1eeea15b99836ffc75bec"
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
