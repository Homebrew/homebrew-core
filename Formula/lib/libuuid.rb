class Libuuid < Formula
  desc "Universally unique id library"
  homepage "https://en.wikipedia.org/wiki/Util-linux"
  url "https://mirrors.edge.kernel.org/pub/linux/utils/util-linux/v2.42/util-linux-2.42.4.tar.xz"
  sha256 "fbd62a100ab7bb8746ba0661255c3c48185b1e9021507c624da01fbc696330ec"
  license all_of: [
    "BSD-3-Clause",
    :public_domain, # lib/md5.c, lib/sha1.c
  ]
  compatibility_version 1

  livecheck do
    formula "util-linux"
  end

  bottle do
    manifest_sha256 "cd1f7c0d649f3bc6b463c7513c04a79b12bbca57eb5118ea45dd2952193cbad3"
    sha256 cellar: :any, arm64_golden_gate: "1fe327c5a9c93b0ed04c4d3baa7b1bad0bddf9aab6d9710dedb3a64d336a6a8d"
    sha256 cellar: :any, arm64_tahoe:       "94294f873fe7e08d2f23c9216aa823b8ef47db06da9df63e8911dc3b512580b8"
    sha256 cellar: :any, arm64_sequoia:     "8c407f40f4ebb53be1ed2e2432554871fd4da201042502e4b5b564b7a3330b42"
    sha256 cellar: :any, arm64_linux:       "3cbe6f537b0c749dddbbe1d3ce25688cb10a9a6c1a667dffbad10a22fe04b579"
    sha256 cellar: :any, x86_64_linux:      "0803b5a2404e9eef914c0f775993f18ac67b360e58dbdff4a333a23016efed95"
  end

  keg_only :shadowed_by_macos, "macOS provides libuuid in libSystem and the uuid.h header"

  conflicts_with "ossp-uuid", because: "both install `libuuid.a`"

  link_overwrite "include/uuid/uuid.h", "lib/libuuid.*", "lib/pkgconfig/uuid.pc", "share/man/man3/uuid*.3"

  deny_network_access!

  def install
    system "./configure", "--disable-all-programs",
                          "--disable-nls",
                          "--disable-silent-rules",
                          "--enable-libuuid",
                          "--localstatedir=#{var}",
                          *std_configure_args
    system "make", "install-strip"

    # Install the correct license and avoid duplicating/conflicting `util-linux` files
    prefix.install "libuuid/COPYING", "Documentation/licenses/COPYING.BSD-3-Clause"
    rm(buildpath.children.select(&:file?))
    rm(man5/"terminal-colors.d.5")

    # TODO: Automatically compress manpages in brew
    Utils::Gzip.compress(*man3.glob("*.3"))
  end

  test do
    # https://github.com/util-linux/util-linux/blob/master/libuuid/src/test_uuid.c
    (testpath/"test.c").write <<~'C'
      #include <stdio.h>
      #include <uuid.h>

      static int test_uuid(const char * uuid, int isValid) {
        static const char * validStr[2] = {"invalid", "valid"};
        uuid_t uuidBits;
        int parsedOk;

        parsedOk = uuid_parse(uuid, uuidBits) == 0;

        printf("%s is %s", uuid, validStr[isValid]);
        if (parsedOk != isValid) {
          printf(" but uuid_parse says %s\n", validStr[parsedOk]);
          return 1;
        }
        printf(", OK\n");
        return 0;
      }

      int main(void) {
        return test_uuid("84949cc5-4701-4a84-895b-354c584a981b", 1);
      }
    C

    system ENV.cc, "test.c", "-o", "test", "-I#{include}/uuid", "-L#{lib}", "-luuid"
    assert_match "OK", shell_output("./test")
  end
end
