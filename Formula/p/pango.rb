class Pango < Formula
  desc "Framework for layout and rendering of i18n text"
  homepage "https://www.gtk.org/docs/architecture/pango"
  url "https://download.gnome.org/sources/pango/1.59/pango-1.59.0.tar.xz"
  sha256 "83e24a8cb7fa42c7a679789bd9793179c9f1777524f25e301b77efd7d1f2bbc0"
  license "LGPL-2.0-or-later"
  compatibility_version 1
  head "https://gitlab.gnome.org/GNOME/pango.git", branch: "main"

  # Pango doesn't follow GNOME's "even-numbered minor is stable" version
  # scheme but they do appear to use 90+ minor/patch versions, which may
  # indicate unstable versions (e.g., 1.90, etc.).
  livecheck do
    url "https://download.gnome.org/sources/pango/cache.json"
    regex(/pango[._-]v?(\d+(?:(?!\.9\d)\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "f8c1386a5d4b688ba7085c4319f5f2810e9815cbef0a6345872d7b89c1e2ffb8"
    sha256 cellar: :any, arm64_golden_gate: "719c00094715c1b400bb1e0a28e6f55584a9610bfaa3876c4ab894b68df6d71e"
    sha256 cellar: :any, arm64_tahoe:       "717a20a6029cb03a37edbd1df22795bc7b41f5b1021bbfeaa111bd4d1fc20a10"
    sha256 cellar: :any, arm64_sequoia:     "5b6ff64dcceaf3e971b903dce9b9e0eba6eb44da3092159ea334237b10d27761"
    sha256 cellar: :any, arm64_linux:       "75a96b272c5d07321501510ad9c41e0deaf846d97c496fc15f237fc72f7960fe"
    sha256 cellar: :any, x86_64_linux:      "83f5fd1eabc861d18cf0b4f7fcb884feb436ab3c58a6b7424a1f7fd3f5abc647"
  end

  depends_on "gobject-introspection" => :build
  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => [:build, :test]
  depends_on "cairo"
  depends_on "fontconfig"
  depends_on "freetype"
  depends_on "fribidi"
  depends_on "glib"
  depends_on "harfbuzz"
  depends_on "libthai"

  deny_network_access!

  def install
    args = %w[
      -Ddefault_library=both
      -Dintrospection=enabled
      -Dfontconfig=enabled
      -Dcairo=enabled
      -Dfreetype=enabled
      -Dlibthai=enabled
    ]

    system "meson", "setup", "build", *args, *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"
  end

  test do
    system bin/"pango-view", "--version"
    (testpath/"test.c").write <<~C
      #include <pango/pangocairo.h>

      int main(int argc, char *argv[]) {
        PangoFontMap *fontmap;
        int n_families;
        PangoFontFamily **families;
        fontmap = pango_cairo_font_map_get_default();
        pango_font_map_list_families (fontmap, &families, &n_families);
        g_free(families);
        return 0;
      }
    C

    flags = shell_output("pkgconf --cflags --libs pangocairo").chomp.split
    system ENV.cc, "test.c", "-o", "test", *flags
    system "./test"
  end
end
