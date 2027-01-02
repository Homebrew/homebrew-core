class Vte3 < Formula
  desc "Terminal emulator widget used by GNOME terminal"
  homepage "https://wiki.gnome.org/Apps/Terminal/VTE"
  url "https://download.gnome.org/sources/vte/0.84/vte-0.84.3.tar.xz"
  sha256 "eb3cfccf16d394956ab3f339115aa20b0c736ffbd279daf980a660deb70f985d"
  license "LGPL-2.0-or-later"
  revision 2
  compatibility_version 1

  bottle do
    manifest_sha256 "f090b59dc14f3b34dc9b8c36a7ce2284784d80427f8852acaf03f7c1847c1179"
    sha256 arm64_golden_gate: "f508d371cc0b6760fa1de02362b3f02089c2fe7815eead30e9c1635ee5c46091"
    sha256 arm64_tahoe:       "f7b0ae96a11069f4cae524a1493fa9151a2c18296ecb0ecefd038daddaef7352"
    sha256 arm64_sequoia:     "ed7fceef67a64d666a7a2805ede4988010f99aed077442cb0a62873ec03b6b19"
    sha256 arm64_linux:       "d0887abc78375c280f1e8b3c3c730911215fe84c87deb9a899fe25d71fdabb2f"
    sha256 x86_64_linux:      "f8fc5afc7c9315fd43adbe47a6c5438f89d628d3067cbb67ea5d3926d7b36108"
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
