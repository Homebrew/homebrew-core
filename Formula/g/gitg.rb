class Gitg < Formula
  desc "GNOME GUI client to view git repositories"
  homepage "https://wiki.gnome.org/Apps/Gitg"
  url "https://download.gnome.org/sources/gitg/50/gitg-50.tar.xz"
  sha256 "331216a86920cd4e8ab9b0036e63cecb3e1a1d1162c61aa31bd6924e985a8154"
  license "GPL-2.0-or-later"
  revision 1

  livecheck do
    url :stable
    regex(/gitg[._-]v?(\d+(?:\.\d+)*)\.t/i)
  end

  bottle do
    manifest_sha256 "cd56f7de1a22ae1c93ff42090a781114c67198aec554988eb4be60c760756f31"
    sha256 arm64_golden_gate: "81b795411f52f6988880ebda2c850e2955d3e2716f27abbf57e88b7909249105"
    sha256 arm64_tahoe:       "3231b75dfc04340b23b79e0db22dd4f72921fe9f6d3e21a268d96d20223e04c1"
    sha256 arm64_sequoia:     "28ecd3e12d6a9cfbb297b4854f6b9fcc8bea36b84443d33e47420ccda1ff10b8"
    sha256 arm64_linux:       "956336beca2c9f2b95929c8117eceda38930d908940a52f0691119acb73a1f35"
    sha256 x86_64_linux:      "dc28acb82b852472dff3fe31f810c79d8d48c25a9e5d07f292e81355a043109c"
  end

  depends_on "gettext" => :build # for `msgfmt`
  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => [:build, :test]
  depends_on "vala" => :build

  depends_on "adwaita-icon-theme"
  depends_on "cairo"
  depends_on "gdk-pixbuf"
  depends_on "glib"
  depends_on "gobject-introspection"
  depends_on "gpgme"
  depends_on "gspell"
  depends_on "gtk+3"
  depends_on "gtksourceview4"
  depends_on "hicolor-icon-theme"
  depends_on "json-glib"
  depends_on "libdazzle"
  depends_on "libgee"
  depends_on "libgit2-glib"
  depends_on "libgit2@1.9" # TODO: migrate to `libgit2`, https://gitlab.gnome.org/GNOME/libgit2-glib/-/work_items/90
  depends_on "libhandy"
  depends_on "libpeas@1"
  depends_on "libsecret"
  depends_on "pango"

  uses_from_macos "libxml2"

  on_macos do
    depends_on "gettext"
  end

  # Fix build with newer GCC rejecting an invalid ESC universal character name
  patch do
    url "https://gitlab.gnome.org/GNOME/gitg/-/commit/22db29e9069042b4e5c07ee496c62c8c63e9b7d5.diff"
    sha256 "570f15ebcf61ff7779ad638120a6542b0f045272c77a5b185a27d2c50f2d3a18"
    type :backport
    resolves "https://gitlab.gnome.org/GNOME/gitg/-/merge_requests/410"
  end

  deny_network_access!

  def install
    # Work-around for build issue with Xcode 15.3: https://gitlab.gnome.org/GNOME/gitg/-/issues/465
    ENV.append_to_cflags "-Wno-incompatible-function-pointer-types" if DevelopmentTools.clang_build_version >= 1500

    # Drop girepository-1.0 typelib loading (Python loader only, disabled here)
    # as it conflicts with libpeas 1.38's girepository-2.0.
    inreplace "gitg/gitg-plugins-engine.vala" do |s|
      s.gsub!(/\t\tvar repo = Introspection\.Repository.*?\n\t\tcatch \(Error e\)\n\t\t\{.*?return;\n\t\t\}\n/m, "")
    end

    ENV["DESTDIR"] = "/"
    system "meson", "setup", "build", "-Dpython=false", *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"
  end

  post_install_steps do
    compile_gsettings_schemas
    update_gtk_icon_cache
  end

  test do
    # Disable this part of test on Linux because display is not available.
    assert_match version.to_s, shell_output("#{bin}/gitg --version") if OS.mac?

    (testpath/"test.c").write <<~C
      #include <libgitg/libgitg.h>

      int main(int argc, char *argv[]) {
        GType gtype = gitg_stage_status_file_get_type();
        return 0;
      }
    C

    ENV.prepend_path "PKG_CONFIG_PATH", dep("libgit2").opt_lib/"pkgconfig"
    flags = shell_output("pkgconf --cflags --libs libgitg-1.0").chomp.split
    system ENV.cc, "test.c", "-o", "test", *flags
    system "./test"
  end
end
