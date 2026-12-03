class Doltlite < Formula
  desc "SQLite fork with Git-style version control via prolly trees"
  homepage "https://github.com/dolthub/doltlite"
  url "https://github.com/dolthub/doltlite/releases/download/v0.51.18/doltlite-autoconf-0.51.18.tar.gz"
  sha256 "5a0fe5b628980b6b8c6de6570ba23492badec6abbc89fc43ffa014ec798a7d32"
  license all_of: ["Apache-2.0", "blessing"]
  head "https://github.com/dolthub/doltlite.git", branch: "master"

  bottle do
    manifest_sha256 "b1eacfd1fb26770b9e0a393c4cc0dabf904db68658ccefde56ee4841e72820d5"
    sha256 cellar: :any, arm64_golden_gate: "bff8251f07c0c6243642e93f985c4e00c2d36bdc6b065828f34b186224380e93"
    sha256 cellar: :any, arm64_tahoe:       "631e81656439bd3ef4bcc947811d74ae944e384f19c2316a452b2ca2d6a76eed"
    sha256 cellar: :any, arm64_sequoia:     "09220832a9a5970397b004293e7f0057ea6246f8e931dcacbc9d8ff3ed715cb4"
    sha256 cellar: :any, arm64_linux:       "bada0dd3a967ff2e36cdfe72461368897082c6143b0b441ba2d01b7b6880b6c2"
    sha256 cellar: :any, x86_64_linux:      "c768533f3699c548d94067e0ab458c6ea7a2201ea11f89a9faaae3fc19d23438"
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
