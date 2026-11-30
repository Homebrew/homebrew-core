class Libcangjie < Formula
  desc "Library implementing the Cangjie input method"
  homepage "https://cangjie.pages.freedesktop.org/projects/libcangjie/"
  url "https://gitlab.freedesktop.org/cangjie/libcangjie/-/archive/v1.4.0/libcangjie-v1.4.0.tar.gz"
  sha256 "644c4f58bc1c62472cc909ed13feba613a9bacac122078dcf30ebc394d0554da"
  license "LGPL-3.0-or-later"

  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => [:build, :test]

  uses_from_macos "sqlite"

  deny_network_access!

  def install
    system "meson", "setup", "build", *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <assert.h>
      #include <cangjie.h>
      #include <string.h>

      int main(void) {
        Cangjie *c;
        CangjieCharList *chars;
        cangjie_new(&c, CANGJIE_VERSION_3, CANGJIE_FILTER_CHINESE);
        cangjie_get_characters(c, "vnd", &chars);
        assert(strcmp(chars->c->chchar, "好") == 0);
        return 0;
      }
    C
    flags = shell_output("#{formula_opt_bin("pkgconf")}/pkgconf --cflags --libs cangjie").strip.split
    system ENV.cc, "test.c", "-o", "test", *flags
    system "./test"

    assert_match version.to_s, (lib/"pkgconfig/cangjie.pc").read
  end
end
