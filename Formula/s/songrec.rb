class Songrec < Formula
  desc "Open-source, cross-platform Shazam client with a GUI"
  homepage "https://songrec.fossplant.re/"
  url "https://github.com/marin-m/SongRec/archive/refs/tags/0.8.4.tar.gz"
  sha256 "63d9bc99a7eed8d40308c8a655c62b39a4acada90804d7e35b3f2d783639b2d6"
  license "GPL-3.0-or-later"
  head "https://github.com/marin-m/SongRec.git", branch: "main"

  bottle do
    manifest_sha256 "4eaa5026426800e66197f55b1c81309b2584bcfebe0c77abb1fbb7ae6d91f209"
    sha256 cellar: :any, arm64_golden_gate: "6b551cc3087ca821168e49be698cd680b0067232ee8eb7922035229a8ad40253"
    sha256 cellar: :any, arm64_tahoe:       "f45a9a420a8f7386eb89434ed510493a9c31f4785e0e70e6f2f029f743ac6d42"
    sha256 cellar: :any, arm64_sequoia:     "c22337e77ce33ecef425d6f372af7a8e2ca50d324d19a3f6d665afd0955e7260"
    sha256 cellar: :any, arm64_linux:       "9777434f13527076b26d7b2355d39ea17482dedae0a5e4f9b02c27c49c2164f0"
    sha256 cellar: :any, x86_64_linux:      "d2e8c456372013e099c4ffe84afbb26e676d5082dafed64d30dc6dae646dafa0"
  end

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

  # Required to test song recognition functionality
  allow_network_access! :test

  def fetch
    system "cargo", "vendor", "--locked"
    File.open(".cargo/config.toml", "a") do |f|
      f.puts <<~TOML
        [source.crates-io]
        replace-with = "vendored-sources"

        [source.vendored-sources]
        directory = "vendor"
      TOML
    end
  end

  def install
    system "meson", "setup", "build", *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"
  end

  test do
    # SongRec is a GUI-first application

    # Check basic CLI availability
    assert_match "Usage: ", shell_output("#{bin}/songrec --help")

    assert_match version.to_s, shell_output("#{bin}/songrec -V")

    # Check song recognition - requires network access
    song = %w[
      data:audio/vnd.shazam.sig;base64,gCX+ypWLFxbIBgAAAJwRlAAAAAAAAAAAAAA
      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
    ].join

    assert_match "KODAK - Krim2Gwer", shell_output("#{bin}/songrec fingerprint-to-recognized-song '#{song}'")
  end
end
