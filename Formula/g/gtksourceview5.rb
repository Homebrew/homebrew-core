class Gtksourceview5 < Formula
  desc "Text view with syntax, undo/redo, and text marks"
  homepage "https://projects.gnome.org/gtksourceview/"
  url "https://download.gnome.org/sources/gtksourceview/5.22/gtksourceview-5.22.1.tar.xz"
  sha256 "b06b636c44e6bd6381ba7f9f737953492b1ef493ab2b18985426192001bcc2b3"
  license "LGPL-2.1-or-later"
  compatibility_version 1

  livecheck do
    url :stable
    regex(/gtksourceview[._-]v?(5\.([0-8]\d*?)?[02468](?:\.\d+)*?)\.t/i)
  end

  bottle do
    manifest_sha256 "b68dd1fae4882654a07f55915fdc4f6f5f25b933527f19147c63ef8e216e8351"
    sha256 arm64_golden_gate: "900b0deda90b07bc66a48f4eab09e282e8530683d6c4c647de899e3b6040d2e1"
    sha256 arm64_tahoe:       "fbc78894c07aded9acb5ac546c06cf614db97f35d8dadd6a5f122f55efe8f50e"
    sha256 arm64_sequoia:     "56eac1098d916b7a6ecffdf474f7c6b4467c7f6978a35d47e7222be323303350"
    sha256 arm64_linux:       "616693873a9f85c94133912adc191ea7192569d380116deef292abe14e3f63df"
    sha256 x86_64_linux:      "5d6d5e0ca5d0f4d02b340c23465f217177b633b01642c354f2ff192a614c8eb0"
  end

  depends_on "gobject-introspection" => :build
  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => [:build, :test]
  depends_on "vala" => :build

  depends_on "cairo"
  depends_on "fontconfig"
  depends_on "fribidi"
  depends_on "gdk-pixbuf"
  depends_on "glib"
  depends_on "graphene"
  depends_on "gtk4"
  depends_on "pango"
  depends_on "pcre2"

  uses_from_macos "libxml2"

  on_macos do
    depends_on "gettext"
  end

  deny_network_access!

  def install
    args = %w[
      -Dintrospection=enabled
      -Dvapi=true
    ]

    system "meson", "setup", "build", *args, *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <gtksourceview/gtksource.h>

      int main(int argc, char *argv[]) {
        gchar *text = gtk_source_utils_unescape_search_text("hello world");
        return 0;
      }
    C

    flags = shell_output("pkgconf --cflags --libs gtksourceview-5").chomp.split
    system ENV.cc, "test.c", "-o", "test", *flags
    system "./test"
  end
end
