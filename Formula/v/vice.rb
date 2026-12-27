class Vice < Formula
  desc "Versatile Commodore Emulator"
  homepage "https://sourceforge.net/projects/vice-emu/"
  url "https://downloads.sourceforge.net/project/vice-emu/releases/vice-3.11.tar.gz"
  sha256 "e1a01e74b277e651b18a15a51d9a9c635bc976ce76ce678ca0009a1739250c96"
  license "GPL-2.0-or-later"
  head "https://svn.code.sf.net/p/vice-emu/code/trunk/vice"

  livecheck do
    url :stable
    regex(%r{url=.*?/vice[._-]v?(\d+(?:\.\d+)+)\.t}i)
  end

  bottle do
    manifest_sha256 "2bb98222026ec8485b0f308f4c78466db023b3e4a691d168a0bdc6fd60d95507"
    sha256 arm64_golden_gate: "c4d007efa39d9b6e6683b293f383d7877cbaf666c343660e1291b850e0de7475"
    sha256 arm64_tahoe:       "801cbc401300fcd71472344d1fcf331ba76a9bc6de7ae68855e6ce800dbc2930"
    sha256 arm64_sequoia:     "921c450e04f990921d2c6f89f2fabb9a29a8c5e2f093c8de3bd4ed797c21034c"
    sha256 arm64_linux:       "78ef97d0cadaa7688028d4bdafac29644f779caf670669d683df7bedf913710c"
    sha256 x86_64_linux:      "9d39f4fb3fce216ae6ad9af6d8202bf207cecbe30c56db113688a0f6eb2d3abe"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "dos2unix" => :build
  depends_on "pkgconf" => :build
  depends_on "texinfo" => :build
  depends_on "xa" => :build

  depends_on "adwaita-icon-theme"
  depends_on "at-spi2-core"
  depends_on "cairo"
  depends_on "flac"
  depends_on "gdk-pixbuf"
  depends_on "giflib"
  depends_on "glew"
  depends_on "glib"
  depends_on "gtk+3"
  depends_on "libogg"
  depends_on "libpng"
  depends_on "libvorbis"
  depends_on "pango"

  uses_from_macos "bison" => :build
  uses_from_macos "flex" => :build
  uses_from_macos "curl"

  on_macos do
    depends_on "bash" => :build # `snapshots-extract.sh` needs bash 4+
    depends_on "gettext"
    depends_on "harfbuzz"
  end

  on_linux do
    depends_on "alsa-lib"
    depends_on "fontconfig"
    depends_on "libevdev"
    depends_on "libx11"
    depends_on "mesa"
    depends_on "pulseaudio"
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    system "./autogen.sh"

    system "./configure", "--disable-arch",
                          "--disable-pdf-docs",
                          "--enable-gtk3ui",
                          "--enable-midi",
                          "--enable-lame",
                          "--enable-ethernet",
                          "--enable-cpuhistory",
                          "--with-flac",
                          "--with-vorbis",
                          "--with-gif",
                          "--with-png",
                          "--without-libusb",
                          *std_configure_args
    system "make", "install"
  end

  test do
    output = shell_output("#{bin}/x64sc -console -limitcycles 1000000", 1)
    assert_match "Initializing chip model", output
  end
end
