class Songrec < Formula
  desc "GUI and CLI Shazam client, written in Rust"
  homepage "https://songrec.fossplant.re/"
  url "https://github.com/marin-m/SongRec/archive/refs/tags/0.8.4.tar.gz"
  sha256 "63d9bc99a7eed8d40308c8a655c62b39a4acada90804d7e35b3f2d783639b2d6"
  license "GPL-3.0-or-later"
  head "https://github.com/marin-m/SongRec.git", branch: "main"

  depends_on "appstream" => :build
  depends_on "blueprint-compiler" => :build
  depends_on "desktop-file-utils" => :build
  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  depends_on "adwaita-icon-theme"
  depends_on "cairo"
  depends_on "ffmpeg"
  depends_on "gdk-pixbuf"
  depends_on "gettext"
  depends_on "glib"
  depends_on "graphene"
  depends_on "gtk4"
  depends_on "harfbuzz"
  depends_on "libadwaita"
  depends_on "librsvg"
  depends_on "libsoup"
  depends_on "pango"

  on_linux do
    depends_on "alsa-lib"
    depends_on "pipewire"
    depends_on "pulseaudio"
  end

  deny_network_access! :test

  def install
    system "meson", "setup", "build", *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"
  end

  test do
    # SongRec is a GUI-first application
    cmd = "#{bin}/songrec --help"

    assert_match "Usage: ", shell_output(cmd)

    cmd = "#{bin}/songrec -V"

    assert_match "songrec " + version.to_s, shell_output(cmd)
  end
end
