class GnomeBuilder < Formula
  desc "Develop software for GNOME"
  homepage "https://apps.gnome.org/Builder/"
  url "https://download.gnome.org/sources/gnome-builder/50/gnome-builder-50.0.tar.xz"
  sha256 "46d54fd13f4f4bdb6eed7d004b499d0b6d9a76a6fafc68ad16c389953fd92f46"
  license "GPL-3.0-or-later"
  revision 1
  head "https://gitlab.gnome.org/GNOME/gnome-builder.git", branch: "main"

  bottle do
    manifest_sha256 "7557815f25b792a0d69fcc5407e874873748153fc65b7cfca78dc6c6bf02a5f1"
    sha256 arm64_golden_gate: "cefdf2aade8e41c420aa7c41dc27e47421eff853984eb83af58e62643c02ab2f"
    sha256 arm64_tahoe:       "2fc66bcf0ba04ccc673f3c2393451f051f4e6751ce0fe30f4b03ac61c83a9235"
    sha256 arm64_sequoia:     "e87159d97ad386a0c58bf4799582e113858c7d3f1264c07d6e24eafc79133461"
    sha256 arm64_linux:       "a6f04e9800ae9fd9a02118c69590ee12b60c4b98755fade74da542383dad6e6a"
    sha256 x86_64_linux:      "bb1ced53fbaf36a662bd358db3100d42bcef82ab9f504d8a178155ba5003fa23"
  end

  depends_on "desktop-file-utils" => :build
  depends_on "gettext" => :build
  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "adwaita-icon-theme"
  depends_on "cairo"
  depends_on "cmark"
  depends_on "editorconfig"
  depends_on "glib"
  depends_on "gobject-introspection"
  depends_on "gtk4"
  depends_on "gtksourceview5"
  depends_on "json-glib"
  depends_on "jsonrpc-glib"
  depends_on "libadwaita"
  depends_on "libdex"
  depends_on "libgit2-glib"
  depends_on "libgit2@1.9" # TODO: migrate to `libgit2`, https://gitlab.gnome.org/GNOME/libgit2-glib/-/work_items/90
  depends_on "libpanel"
  depends_on "libpeas"
  depends_on "libspelling"
  depends_on "libyaml"
  depends_on "llvm"
  depends_on "pango"
  depends_on "template-glib"
  depends_on "vte3"

  uses_from_macos "libxml2"

  on_macos do
    depends_on "gettext"
  end

  fails_with :gcc do
    version "12"
    cause "https://gitlab.gnome.org/GNOME/gnome-builder/-/issues/2176"
  end

  # FIXME: https://gitlab.gnome.org/GNOME/gnome-builder/-/work_items/2415
  patch :DATA

  deny_network_access!

  def install
    # Prevent Meson post install steps from running
    ENV["DESTDIR"] = "/"

    args = %w[
      -Dplugin_flatpak=false
      -Dplugin_html_preview=false
      -Dplugin_manuals=false
      -Dplugin_markdown_preview=false
      -Dplugin_sphinx_preview=false
      -Dplugin_update_manager=false
      -Dwebkit=disabled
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
    assert_equal "GNOME Builder #{version}", shell_output("#{bin}/gnome-builder --version").strip
  end
end

__END__
diff --git a/meson.build b/meson.build
index 384a2e8de..fcbca4f97 100644
--- a/meson.build
+++ b/meson.build
@@ -351,6 +351,8 @@ else
 endif
 
 check_functions = [
+  ['HAVE_PIPE2', 'pipe2'],
+
   # pty
   ['HAVE_GRANTPT', 'grantpt'],
   ['HAVE_POSIX_OPENPT', 'posix_openpt'],
diff --git a/src/libide/threading/ide-unix-fd-map.c b/src/libide/threading/ide-unix-fd-map.c
index 47f604727..0a69094dd 100644
--- a/src/libide/threading/ide-unix-fd-map.c
+++ b/src/libide/threading/ide-unix-fd-map.c
@@ -422,7 +422,7 @@ ide_unix_fd_map_steal_from (IdeUnixFDMap  *self,
   return TRUE;
 }
 
-#ifdef __APPLE__
+#ifndef HAVE_PIPE2
 static int
 pipe2 (int      fd_pair[2],
        unsigned flags)
