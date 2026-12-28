class Vte3 < Formula
  desc "Terminal emulator widget used by GNOME terminal"
  homepage "https://wiki.gnome.org/Apps/Terminal/VTE"
  url "https://download.gnome.org/sources/vte/0.84/vte-0.84.3.tar.xz"
  sha256 "eb3cfccf16d394956ab3f339115aa20b0c736ffbd279daf980a660deb70f985d"
  license "LGPL-2.0-or-later"
  revision 1
  compatibility_version 1

  bottle do
    manifest_sha256 "76a3e4d66bc473b23214815deb84f3323ea61857e5f80f0bf61f3ed001713c43"
    sha256 arm64_golden_gate: "85cb1c4f27577cbe1b06643275c7a527115af87a7692aa84abd17e9c30e54c60"
    sha256 arm64_tahoe:       "0efc6fe179ebffd0808fd8b4dd08e9e1b214a5a9ffb47d3561da7cc57d90b9c8"
    sha256 arm64_sequoia:     "7ce429bd534279a14084498f8c231761bda26a6a3768c70a55e70c53a33ddca6"
    sha256 arm64_linux:       "c74b370d7623bb0df6fc2133fc9ade82cc1ecd5d233f830dc872da73ec55a537"
    sha256 x86_64_linux:      "e06ed7092ea450beaa9d4d2bc5c6eeaaa5eb122ee5b5496748961374cf51f040"
  end

  depends_on "fast_float" => :build
  depends_on "gettext" => :build
  depends_on "gobject-introspection" => :build
  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => [:build, :test]
  depends_on "vala" => :build

  depends_on "at-spi2-core"
  depends_on "cairo"
  depends_on "fribidi"
  depends_on "gdk-pixbuf"
  depends_on "glib"
  depends_on "gnutls"
  depends_on "graphene"
  depends_on "gtk+3"
  depends_on "gtk4"
  depends_on "icu4c@79"
  depends_on "lz4"
  depends_on "pango"
  depends_on "pcre2"
  depends_on "simdutf"

  uses_from_macos "python" => :build

  on_macos do
    depends_on "llvm" => :build if DevelopmentTools.clang_build_version <= 1699
    depends_on "gettext"
  end

  on_linux do
    depends_on "systemd"
  end

  # https://developer.apple.com/xcode/cpp/#c++23
  fails_with :clang do
    build 1699
    cause "Requires C++23 std::out_ptr"
  end

  # https://en.cppreference.com/cpp/compiler_support/23#cpp_lib_out_ptr_202106L
  fails_with :gcc do
    version "13"
    cause "Requires C++23 std::out_ptr"
  end

  deny_network_access!

  def install
    ENV["XML_CATALOG_FILES"] = etc/"xml/catalog"

    system "meson", "setup", "build", "-Dgir=true",
                                      "-Dgtk3=true",
                                      "-Dgtk4=true",
                                      "-Dgnutls=true",
                                      "-Dvapi=true",
                                      "-D_b_symbolic_functions=false",
                                      *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <vte/vte.h>

      int main(int argc, char *argv[]) {
        guint v = vte_get_major_version();
        return 0;
      }
    C
    flags = shell_output("pkgconf --cflags --libs vte-2.91").chomp.split
    system ENV.cc, "test.c", "-o", "test", *flags
    system "./test"

    flags = shell_output("pkgconf --cflags --libs vte-2.91-gtk4").chomp.split
    system ENV.cc, "test.c", "-o", "test", *flags
    system "./test"
  end
end
