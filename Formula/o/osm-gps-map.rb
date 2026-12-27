class OsmGpsMap < Formula
  desc "GTK+ library to embed OpenStreetMap maps"
  homepage "https://github.com/nzjrs/osm-gps-map"
  url "https://github.com/nzjrs/osm-gps-map/releases/download/1.2.3/osm-gps-map-1.2.3.tar.gz"
  sha256 "d153c38fbdc3d6831fd58c43bdca1d0e663885a49899fcdb04f089cca54eb6f6"
  license "GPL-2.0-or-later"

  bottle do
    manifest_sha256 "bc8f803583680f7bb783a60db8fcc77c98de58401e938c6e782b4dbbbd7d0cfc"
    sha256               arm64_golden_gate: "b7801d458ad54b182bfde77a3c8854aef1b6d056abbd72307f15eba1081f9fc1"
    sha256               arm64_tahoe:       "730201a8c8c5441c5f2de9a395e343c90f58403160e7cb357d6e5b41afd0bd79"
    sha256               arm64_sequoia:     "7667e71a69e49eee43b927a4b7a6da452b92c8fde578e0d14853a1ebc9572772"
    sha256 cellar: :any, arm64_linux:       "fd7cdf7d11aef7bf7f6f0e626a8d8ac5ef1cbd1d86bfcdcfc774c82b9cb10a7c"
    sha256 cellar: :any, x86_64_linux:      "91ffa14f7771fa8b01e35e19c9f673b4c462c3b23d1cbe55800484943922a9d8"
  end

  head do
    url "https://github.com/nzjrs/osm-gps-map.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "autoconf-archive" => :build
    depends_on "automake" => :build
    depends_on "gtk-doc" => :build
    depends_on "libtool" => :build
  end

  depends_on "gobject-introspection" => :build
  depends_on "pkgconf" => [:build, :test]

  depends_on "cairo"
  depends_on "gdk-pixbuf"
  depends_on "glib"
  depends_on "gtk+3"
  depends_on "libsoup"

  on_macos do
    depends_on "at-spi2-core"
    depends_on "gettext"
    depends_on "harfbuzz"
    depends_on "pango"
  end

  on_linux do
    depends_on "xorg-server" => :test
  end

  deny_network_access!

  def install
    # `g-ir-scanner` cannot parse C23 `typeof` in Clang headers
    # https://gitlab.gnome.org/GNOME/gobject-introspection/-/merge_requests/570
    ENV["ac_cv_prog_cc_c23"] = "no"

    configure = build.head? ? "./autogen.sh" : "./configure"
    system configure, "--disable-silent-rules", "--enable-introspection", *std_configure_args
    system "make", "install"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <osm-gps-map.h>

      int main(int argc, char *argv[]) {
        OsmGpsMap *map;
        gtk_init (&argc, &argv);
        map = g_object_new (OSM_TYPE_GPS_MAP, NULL);
        return 0;
      }
    C

    flags = shell_output("pkgconf --cflags --libs osmgpsmap-1.0").chomp.split
    system ENV.cc, "test.c", "-o", "test", *flags
    if OS.linux? && ENV.exclude?("DISPLAY")
      system formula_opt_bin("xorg-server")/"xvfb-run", "./test"
    else
      system "./test"
    end
  end
end
