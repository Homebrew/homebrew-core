class Libksba < Formula
  desc "X.509 and CMS library"
  homepage "https://www.gnupg.org/related_software/libksba/"
  url "https://gnupg.org/ftp/gcrypt/libksba/libksba-1.9.2.tar.bz2"
  sha256 "c7e7cf0fa8c556bcd80758bf2dc842bc023fd07461ea684789029db4252c1122"
  license any_of: ["LGPL-3.0-or-later", "GPL-2.0-or-later"]
  compatibility_version 1

  livecheck do
    url "https://gnupg.org/ftp/gcrypt/libksba/"
    regex(/href=.*?libksba[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "fde93838f51c8068231c91c5ff78ff896246a8039141c15f79156bb8e76e7621"
    sha256 cellar: :any, arm64_golden_gate: "13d2770972d7d3ebb6320b6ba12c1aaa7d74625284c1645e16ea2e3a67880a4d"
    sha256 cellar: :any, arm64_tahoe:       "5072fbea28186f99786679e69cb63263c4ea01134147ed82ca2d091c5cc21eaa"
    sha256 cellar: :any, arm64_sequoia:     "ad8ea6de9d005f55ffa96edef63cdca7d6ad6670aec99f9cfa1b97b0e499f091"
    sha256 cellar: :any, arm64_linux:       "ed159621b1c8430a445b5b688b775cf842c39e9c198be27981be57a6f8190000"
    sha256 cellar: :any, x86_64_linux:      "8b3ca3ea058946717828412be754e7774ac3f4947af8ec8815408cd46e151b94"
  end

  depends_on "libgpg-error"

  deny_network_access!

  def install
    system "./configure", "--disable-dependency-tracking",
                          "--disable-silent-rules",
                          "--prefix=#{prefix}"
    system "make", "check"
    system "make", "install"

    # avoid triggering mandatory rebuilds of software that hard-codes this path
    inreplace [bin/"ksba-config", lib/"pkgconfig/ksba.pc"], prefix, opt_prefix
  end

  test do
    (testpath/"ksba-test.c").write <<~C
      #include "ksba.h"
      #include <stdio.h>
      int main() {
        printf("%s", ksba_check_version(NULL));
        return 0;
      }
    C

    ENV.append_to_cflags shell_output("#{bin}/ksba-config --cflags").strip
    ENV.append "LDLIBS", shell_output("#{bin}/ksba-config --libs").strip

    system "make", "ksba-test"
    assert_equal version.to_s, shell_output("./ksba-test")
  end
end
