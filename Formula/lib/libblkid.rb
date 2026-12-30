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

  bottle do
    manifest_sha256 "03d279eb79712fec50afd7ddf0bae637a8841d993a4f5d03a056d3c7d7dbf98b"
    sha256 cellar: :any, arm64_golden_gate: "fd632d59428fd79790ae54124c474b8f94de5fd1e4cade99121be13a83d118b3"
    sha256 cellar: :any, arm64_tahoe:       "dcfd4a0d04aea0fb6bfd5060fc53459507f48e29afb3b2573e5a8ec009abe6f4"
    sha256 cellar: :any, arm64_sequoia:     "df2709e676e4854af5616c19a7718ea42d338147e7fe95f9f8fe7748cdc502b0"
    sha256 cellar: :any, arm64_linux:       "075d69bdac865c51bf126f57574320faf6c414ddad053fe41d3395aeb4d8b999"
    sha256 cellar: :any, x86_64_linux:      "e8e73817769c77e1e9f5972687f07845b36901c1312700e41ff192859256e974"
  end

  link_overwrite "include/blkid/blkid.h", "lib/libblkid.*", "lib/pkgconfig/blkid.pc", "share/man/man3/libblkid.3"

  deny_network_access!

  def install
    system "./configure", "--disable-all-programs",
                          "--disable-nls",
                          "--disable-silent-rules",
                          "--enable-libblkid",
                          *std_configure_args
    system "make", "install-strip"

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
