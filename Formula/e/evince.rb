class Evince < Formula
  desc "GNOME document viewer"
  homepage "https://apps.gnome.org/Evince/"
  url "https://download.gnome.org/sources/evince/48/evince-48.6.tar.xz"
  sha256 "94aa305ecab7588fd72862489bb1cc75148a8f3a5f993ed33e6a30d2671c473f"
  license "GPL-2.0-or-later"

  bottle do
    manifest_sha256 "e3febe820a67a2517f0256bd7cb1b3e2b8e550ba9e373bf9b279c068ddba0046"
    sha256 arm64_golden_gate: "85220e3bb5296a77bc6c5a7409d20385f6e5adbd6cb945694ef7758dc57b114d"
    sha256 arm64_tahoe:       "2d526c6e97fea6dfe17f8034a18c0311612bf11d79a9abe4f28fbf0c9696af39"
    sha256 arm64_sequoia:     "3817b4d41c5b8fe2d7c9c092aa2ebfb587ab2351843aab8ae3dcd786f1bfc82e"
    sha256 arm64_linux:       "6420463fdaf22f4aaf176928b4d67e22649b780f2f8e28ca4eb5b9b3a13973ab"
    sha256 x86_64_linux:      "f27194fa67d2850914b6a6409e945654e02c6ce81508764af5a629a603b911ff"
  end

  depends_on "desktop-file-utils" => :build # for update-desktop-database
  depends_on "gettext" => :build # for msgfmt
  depends_on "gobject-introspection" => :build
  depends_on "itstool" => :build
  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build

  depends_on "adwaita-icon-theme"
  depends_on "at-spi2-core"
  depends_on "cairo"
  depends_on "djvulibre"
  depends_on "gdk-pixbuf"
  depends_on "glib"
  depends_on "gspell"
  depends_on "gtk+3"
  depends_on "hicolor-icon-theme"
  depends_on "libarchive"
  depends_on "libgxps"
  depends_on "libhandy"
  depends_on "libsecret"
  depends_on "libspectre"
  depends_on "libtiff"
  depends_on "pango"
  depends_on "poppler"

  uses_from_macos "libxml2"

  on_macos do
    depends_on "gettext"
  end

  on_linux do
    depends_on "zlib-ng-compat"
  end

  # Fix test build outside glibc
  patch do
    url "https://gitlab.gnome.org/GNOME/evince/-/commit/ab0a03ea9cf9c1a9fcb951685fd37cd4e1a666bd.diff"
    sha256 "33db05f7fdc361fcec1db65dff339f2dfddbbaa7d4b484e796f6b1bafab8e18a"
    type :cherry_pick
    resolves "https://gitlab.gnome.org/GNOME/evince/-/merge_requests/891"
  end

  deny_network_access!

  def install
    # `test-ev-spawn` needs `gio/gdesktopappinfo.h`, which macOS GLib does not install.
    inreplace "shell/meson.build", "if gio_unix_dep.found()",
              "if gio_unix_dep.found() and cc.has_header('gio/gdesktopappinfo.h', dependencies: gio_unix_dep)"

    ENV["DESTDIR"] = "/"

    args = %w[
      -Dnautilus=false
      -Dcomics=enabled
      -Ddjvu=enabled
      -Dpdf=enabled
      -Dps=enabled
      -Dtiff=enabled
      -Dxps=enabled
      -Dgtk_doc=false
      -Dintrospection=true
      -Ddbus=false
      -Dgspell=enabled
    ]
    system "meson", "setup", "build", *args, *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"
  end

  post_install_steps do
    compile_gsettings_schemas
    update_gtk_icon_cache
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/evince --version")
  end
end
