class Fontforge < Formula
  desc "Command-line outline and bitmap font editor/converter"
  homepage "https://fontforge.github.io"
  url "https://github.com/fontforge/fontforge/releases/download/20251009/fontforge-20251009.tar.xz"
  sha256 "69046500185a5581b58139dfad30c0b3d8128f00ebbfddc31f2fcf877e329e52"
  license "GPL-3.0-or-later"
  revision 3
  compatibility_version 1
  head "https://github.com/fontforge/fontforge.git", branch: "master"

  bottle do
    manifest_sha256 "beb2727d77abe25a2825c44b1f4370148359fb117c77386bf2cdd7e5739a91bc"
    sha256 arm64_golden_gate: "6d8dec9d8ccbc6e91d5924b790efe2d6ef0d5dff55cf9a2becb1ae843f4ef862"
    sha256 arm64_tahoe:       "ccaf8765b85d418468852c583863f847546889cf26f5d93a3b3120d6ab088a46"
    sha256 arm64_sequoia:     "ca674b6333001b5df677f13d57b766d7ae6e3eb1b2ec2c6f146cc78a1e8aa58d"
    sha256 arm64_linux:       "76c06ec6e78f5c80464f3128048cb5fce85e2a4ed7a6b53887abc9c0534f61e0"
    sha256 x86_64_linux:      "417b4a9aae4b4f0be817d2f3206664a65df23dd8a884de78be81fd8149535b05"
  end

  depends_on "cmake" => :build
  depends_on "gettext" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build

  depends_on "cairo"
  depends_on "fontconfig"
  depends_on "freetype"
  depends_on "giflib"
  depends_on "glib"
  depends_on "jpeg-turbo"
  depends_on "libpng"
  depends_on "libspiro"
  depends_on "libtiff"
  depends_on "libtool"
  depends_on "libuninameslist"
  depends_on "pango"
  depends_on "python@3.15"
  depends_on "readline"
  depends_on "woff2"

  uses_from_macos "libxml2"

  on_macos do
    depends_on "brotli"
    depends_on "gettext"
  end

  on_linux do
    depends_on "zlib-ng-compat"
  end

  resource "homebrew-testdata", :test do
    url "https://raw.githubusercontent.com/fontforge/fontforge/1346ce6e4c004c312589fdb67e31d4b2c32a1656/tests/fonts/Ambrosia.sfd"
    sha256 "6a22acf6be4ab9e5c5a3373dc878030b4b8dc4652323395388abe43679ceba81"
  end

  allow_network_access! :test

  def install
    args = %W[
      -DENABLE_GUI=OFF
      -DENABLE_FONTFORGE_EXTRAS=ON
      -DPython3_EXECUTABLE=#{python3}
      -DPYHOOK_INSTALL_DIR=#{Language::Python.site_packages(python3)}
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  def caveats
    on_macos do
      <<~TEXT
        This formula only installs the command line utilities.

        FontForge.app can be downloaded directly from the website:
          https://fontforge.github.io

        Alternatively, install with Homebrew Cask:
          brew install --cask fontforge
      TEXT
    end
  end

  test do
    system bin/"fontforge", "-version"
    system bin/"fontforge", "-lang=py", "-c", "import fontforge; fontforge.font()"
    system python3, "-c", "import fontforge; fontforge.font()"

    resource("homebrew-testdata").stage do
      ffscript = "fontforge.open('Ambrosia.sfd').generate('#{testpath}/Ambrosia.woff2')"
      system bin/"fontforge", "-c", ffscript
    end
    assert_path_exists testpath/"Ambrosia.woff2"

    fileres = shell_output("/usr/bin/file #{testpath}/Ambrosia.woff2")
    assert_match "Web Open Font Format (Version 2)", fileres
  end
end
