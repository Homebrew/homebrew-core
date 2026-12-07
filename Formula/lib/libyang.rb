class Libyang < Formula
  desc "YANG data modeling language library"
  homepage "https://github.com/CESNET/libyang"
  url "https://github.com/CESNET/libyang/archive/refs/tags/v6.4.13.tar.gz"
  sha256 "bf78a437225027ce9e20d2c449b7853204d7fd450bb00fb01e83339145561a86"
  license "BSD-3-Clause"

  bottle do
    rebuild 1
    manifest_sha256 "680a880b3b4bfdfe59d0f994543cf55c20988e818c8ce2a2cbf92c3d0d3085ba"
    sha256 arm64_golden_gate: "cf2ed679894c08af63adb4448a097a01d346dc5b02aeed73ba4494e39f704498"
    sha256 arm64_tahoe:       "282fb843c34bdf5bca16466b0e5c5338ccbb1228387ab227b879513d1cba4ed8"
    sha256 arm64_sequoia:     "963569741da67086269cde070cbaada0d6f9db65e2e4711deda7cb544b97e5c8"
    sha256 arm64_linux:       "2048489135cc8a00401299c9a1e96a36aa26542c80291e5461f91bfe78e61407"
    sha256 x86_64_linux:      "b488a6220b94080db9d069bd41150d80076e33efe0d50cd25f9d047c55d6c461"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "pcre2"

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args, "-DCMAKE_INSTALL_RPATH=#{lib}"
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    # A small standalone module exercises basic schema parsing and tree output.
    (testpath/"homebrew-libyang-test.yang").write <<~YANG
      module homebrew-libyang-test {
        namespace "urn:homebrew:libyang:test";
        prefix hblt;

        container settings {
          leaf hostname {
            type string;
          }

          list interface {
            key "name";

            leaf name {
              type string;
            }

            leaf enabled {
              type boolean;
            }
          }
        }
      }
    YANG

    expected_tree = <<~TREE
      module: homebrew-libyang-test
        +--rw settings
           +--rw hostname?   string
           +--rw interface* [name]
              +--rw name       string
              +--rw enabled?   boolean
    TREE

    (testpath/"test.c").write <<~C
      #include <stdio.h>
      #include <stdlib.h>
      #include <libyang/libyang.h>
      #include <libyang/parser_schema.h>
      #include <libyang/printer_schema.h>

      int main(int argc, char *argv[]) {
        struct ly_ctx *ctx = NULL;
        struct lys_module *module = NULL;
        char *tree = NULL;
        int ret = 1;

        if (argc != 2) {
          return 1;
        }

        if (ly_ctx_new(ly_yang_module_dir(), 0, &ctx) != LY_SUCCESS) {
          return 1;
        }

        if (lys_parse_path(ctx, argv[1], LYS_IN_YANG, &module) != LY_SUCCESS) {
          goto cleanup;
        }

        if (lys_print_mem(&tree, module, LYS_OUT_TREE, 0) != LY_SUCCESS) {
          goto cleanup;
        }

        fputs(tree, stdout);
        ret = 0;

      cleanup:
        free(tree);
        ly_ctx_destroy(ctx);
        return ret;
      }
    C

    # Compile and run a program that links libyang and renders the module tree.
    system ENV.cc, "test.c", "-I#{include}", "-L#{lib}", "-lyang", "-o", "test"
    assert_equal expected_tree, shell_output("./test homebrew-libyang-test.yang")

    # Check the installed CLI reports the formula version and renders the same tree.
    assert_match version.to_s, shell_output("#{bin}/yanglint --version")
    assert_equal expected_tree, shell_output("#{bin}/yanglint -f tree homebrew-libyang-test.yang")
  end
end
