class Doltlite < Formula
  desc "SQLite fork with Git-style version control via prolly trees"
  homepage "https://github.com/dolthub/doltlite"
  url "https://github.com/dolthub/doltlite/releases/download/v0.51.17/doltlite-autoconf-0.51.17.tar.gz"
  sha256 "2281926ff0387d4a1404032c9ad3e608dc39f6e2df7401f03a0a815583c736ec"
  license all_of: ["Apache-2.0", "blessing"]
  head "https://github.com/dolthub/doltlite.git", branch: "master"

  bottle do
    manifest_sha256 "eaa116ceb8c56ad513d50482e30604cde4787cb4a317a3a7a50d62cec4eae7cf"
    sha256 cellar: :any, arm64_golden_gate: "6c6c8ce71a9eeb2808e1e3d8131af8533fdd244860e001fdb9dae3f300164943"
    sha256 cellar: :any, arm64_tahoe:       "90ff3f9f327a35f749467f869ce1a8b669f779a346aed4617e2b0bafde0b13d0"
    sha256 cellar: :any, arm64_sequoia:     "746a16db49faf86f0e4ba9425a0f84cb81c2ff631ca42b9b536269a4f9c11fc7"
    sha256 cellar: :any, arm64_linux:       "bb85314132799aaf66843e00e37db931164dc29c79e1792e2474cd18fbb83c46"
    sha256 cellar: :any, x86_64_linux:      "67d7c285343ed317a22e5c2584d1944a19580f375cc43502f629219579cb9eb1"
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
