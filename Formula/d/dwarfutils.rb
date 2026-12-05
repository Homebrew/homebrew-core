class Dwarfutils < Formula
  desc "Dump and produce DWARF debug information in ELF objects"
  homepage "https://www.prevanders.net/dwarf.html"
  url "https://www.prevanders.net/libdwarf-2.3.4.tar.xz"
  sha256 "099e338ee44e4e34817c8ecce5a88c591dc03a60abeb86f9180f0b89357821a8"
  license all_of: ["BSD-2-Clause", "LGPL-2.1-or-later", "GPL-2.0-or-later"]
  version_scheme 1
  compatibility_version 1

  livecheck do
    url :homepage
    regex(%r{href=(?:["']?|.*?/)libdwarf[._-]v?(\d+(?:\.\d+)+)\.t}i)
  end

  bottle do
    manifest_sha256 "5912badc7c97c82571639cf281ba9af4f64cb5a3e468add5611d3c76b5e278f1"
    sha256 arm64_golden_gate: "8ac7739814a82cbe0cebea3366403cc4f438dce8261d94f80e0deb7068c5514e"
    sha256 arm64_tahoe:       "40f61b040c0dc5a0b0d580e73822070540805ec3ba1c23fcc39a24d8a375c636"
    sha256 arm64_sequoia:     "55970a345a30b39994d6153202050a18d4b3a2ad8061729cacd5acea65a5ffab"
    sha256 arm64_linux:       "bea6c8149c3c414f7f60e08bda8d82080100fdc172da82e708bb395aaaad0052"
    sha256 x86_64_linux:      "05fe58083387a3ff925ef822cd91dcfab279119d4c187a41639dacdb6ed2f54c"
  end

  head do
    url "https://github.com/davea42/libdwarf-code.git", branch: "main"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "libtool" => :build
  end

  depends_on "pkgconf" => :build

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    system "sh", "autogen.sh" if build.head?
    system "./configure", "--enable-shared", *std_configure_args
    system "make", "install"
  end

  test do
    system bin/"dwarfdump", "-V"

    (testpath/"test.c").write <<~C
      #include <dwarf.h>
      #include <libdwarf.h>
      #include <stdio.h>
      #include <string.h>

      int main(void) {
        const char *out = NULL;
        int res = dwarf_get_children_name(0, &out);

        if (res != DW_DLV_OK) {
          printf("Getting name failed\\n");
          return 1;
        }

        if (strcmp(out, "DW_children_no") != 0) {
          printf("Name did not match: %s\\n", out);
          return 1;
        }

        return 0;
      }
    C
    system ENV.cc, "-I#{include}/libdwarf-#{version.major}", "test.c", "-L#{lib}", "-ldwarf", "-o", "test"
    system "./test"
  end
end
