class Libblkid < Formula
  desc "Block device identification library"
  homepage "https://en.wikipedia.org/wiki/Util-linux"
  url "https://mirrors.edge.kernel.org/pub/linux/utils/util-linux/v2.42/util-linux-2.42.4.tar.xz"
  sha256 "fbd62a100ab7bb8746ba0661255c3c48185b1e9021507c624da01fbc696330ec"
  license all_of: [
    "LGPL-2.1-or-later",
    "BSD-2-Clause", # lib/xxhash.c
    "BSD-3-Clause", # lib/randutils.c
    "MIT",          # lib/crc64.c
    :public_domain, # lib/
  ]
  compatibility_version 1

  livecheck do
    formula "util-linux"
  end

  link_overwrite "include/blkid/blkid.h", "lib/libblkid.*", "lib/pkgconfig/blkid.pc", "share/man/man3/libblkid.3"

  deny_network_access!

  def install
    system "./configure", "--disable-all-programs",
                          "--disable-nls",
                          "--disable-silent-rules",
                          "--enable-libblkid",
                          *std_configure_args
    system "make", "install"

    # Install the correct license and avoid duplicating/conflicting `util-linux` files
    prefix.install "libblkid/COPYING", "Documentation/licenses/COPYING.LGPL-2.1-or-later"
    rm(buildpath.children.select(&:file?))
    rm(man5/"terminal-colors.d.5")
  end

  test do
    (testpath/"test.c").write <<~C
      #include <stdio.h>
      #include <blkid.h>

      int main(void) {
        blkid_probe pr = blkid_new_probe_from_filename("./data");
        if (!pr) {
          printf("failed to create a new libblkid probe");
          return 1;
        }
        printf("size: %jd", (intmax_t)blkid_probe_get_size(pr));
        return 0;
      }
    C

    (testpath/"data").write "homebrew"
    system ENV.cc, "test.c", "-o", "test", "-I#{include}/blkid", "-L#{lib}", "-lblkid"
    assert_equal "size: 8", shell_output("./test")
  end
end
