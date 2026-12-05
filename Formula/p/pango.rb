class Pango < Formula
  desc "Framework for layout and rendering of i18n text"
  homepage "https://www.gtk.org/docs/architecture/pango"
  url "https://download.gnome.org/sources/pango/1.58/pango-1.58.3.tar.xz"
  sha256 "bab2411e28bfa926997be9846761ca67f6eb333f57d3bd6ef27fc576f9a38aac"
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
    manifest_sha256 "91529cf81688900739fac8fc1568c44d192b283dcc437228af24f0d6567062b0"
    sha256 cellar: :any, arm64_golden_gate: "328b2d13d4e94cea284d3e12316ae1385043858fb3b2507f02ec1e5c0b59d0b1"
    sha256 cellar: :any, arm64_tahoe:       "5124177192af189175c2b684da72d2060f3838fc39a56f8ad80e9e779b6c0c5d"
    sha256 cellar: :any, arm64_sequoia:     "378c657ca01cb935941b9f93e8346f6291d4af1f0ae7f556d0a6f826d8fbb866"
    sha256 cellar: :any, arm64_linux:       "8e19c57e7911f017887fdc8e4190a556ef07e4d5118e79e9d4ad34affbb6440a"
    sha256 cellar: :any, x86_64_linux:      "3425cfb0ac9f9c3b2fc099da03762dc8e539259767535edfb12ad2f9bf7674d5"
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
