class Libcangjie < Formula
  desc "Library implementing the Cangjie input method"
  homepage "https://cangjie.pages.freedesktop.org/projects/libcangjie/"
  url "https://gitlab.freedesktop.org/cangjie/libcangjie/-/archive/v1.4.0/libcangjie-v1.4.0.tar.gz"
  sha256 "644c4f58bc1c62472cc909ed13feba613a9bacac122078dcf30ebc394d0554da"
  license "LGPL-3.0-or-later"

  bottle do
    manifest_sha256 "02e730a0c0dc0284d6302c29bd569edc71f0bb6edc7c919fada2e2be25151099"
    sha256 arm64_golden_gate: "c8cce8b23d3393ea5c5a2ab2d2ab8f62939ecadea2d802afeb8aa6d1d18883a4"
    sha256 arm64_tahoe:       "5465e3837234e23cac77ec257f7d2a906408c6bfc07f5a15fad041e4c3de634a"
    sha256 arm64_sequoia:     "e2c013676907badd03da247ad7b6a0d3b7379fcce6ae9ef6e03d6cf212e5ecc4"
    sha256 arm64_linux:       "5fad3c2ee35688395d7fbb9018a363c78660f3b50e1837e24c4ac9998be12265"
    sha256 x86_64_linux:      "1ce8e4c5e594b77ee18059aea79b5d4948e4f3bd1d8d480ad973d799c20441c3"
  end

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
