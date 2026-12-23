class Evince < Formula
  desc "GNOME document viewer"
  homepage "https://apps.gnome.org/Evince/"
  url "https://download.gnome.org/sources/evince/48/evince-48.7.tar.xz"
  sha256 "a8f2a33fd417a9def45373ed2254a3129c702731115682471b457da047b6b830"
  license "GPL-2.0-or-later"

  bottle do
    manifest_sha256 "5bc46b3acf2536a500e1cf2e87f3cdcc86b975b0cba1c71ab0f8b5f05112c5f0"
    sha256 arm64_golden_gate: "07cdd99eb74cc5c8595bf7cf434398ba092a530fe4c4727777410f13617ec111"
    sha256 arm64_tahoe:       "5235793b68b8603ac8d3a8a86d85ed20f988bd89dbbd225296a6e9d7bf5d2be9"
    sha256 arm64_sequoia:     "570f6c257a770a98b10b059dc836c8746c5f48e88615c37da7f26d667fb3d5e4"
    sha256 arm64_linux:       "34c0ce0e1ed712fb1f4cc5290168e28944759240ff467e7d50f8d12e85169081"
    sha256 x86_64_linux:      "4ff849073a7b6407ec7aea6e076070ff82e0bdde92322fff23689b910c86c3f0"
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
