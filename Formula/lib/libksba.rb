class Libksba < Formula
  desc "X.509 and CMS library"
  homepage "https://www.gnupg.org/related_software/libksba/"
  url "https://gnupg.org/ftp/gcrypt/libksba/libksba-1.9.3.tar.bz2"
  sha256 "56738cd7b2cf8f614dd3e6da5d54108b94c554d902054426ed479b92986c7217"
  license any_of: ["LGPL-3.0-or-later", "GPL-2.0-or-later"]
  compatibility_version 1

  livecheck do
    url "https://gnupg.org/ftp/gcrypt/libksba/"
    regex(/href=.*?libksba[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "a6542bc85797434f573992a029c4574a15a3f3fe46bc11fac98149ea540fa6af"
    sha256 cellar: :any, arm64_golden_gate: "15c6ff7f140094b7f2148ac7800957806b0eb693e33ff3585b7d3ef8597f6b2e"
    sha256 cellar: :any, arm64_tahoe:       "11ce2bdac8665e8390d49c93bbe0b68eeb631a69221b6a3ac7cfd35eb12b279e"
    sha256 cellar: :any, arm64_sequoia:     "dfa42a27796133e89acaba4cd37d0ef387d512db23dc1b57f374314d7677de28"
    sha256 cellar: :any, arm64_linux:       "5214c550ab0c2529bddab947e2352d7c04c5d7db4062e8c8e50acfc2129badc2"
    sha256 cellar: :any, x86_64_linux:      "243de635e0bcb9e04feb7373883d2eb4690eeb67ce2c88f2169d4b49c5ef9b50"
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
