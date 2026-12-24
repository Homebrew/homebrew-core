class Gnumeric < Formula
  desc "GNOME Spreadsheet Application"
  homepage "https://projects.gnome.org/gnumeric/"
  url "https://download.gnome.org/sources/gnumeric/1.12/gnumeric-1.12.63.tar.xz"
  sha256 "235dd9961635f9f8d378cfbf53cf63c28090639cf5b6aa9e06fd52a6def1eeb4"
  license any_of: ["GPL-3.0-only", "GPL-2.0-only"]

  bottle do
    manifest_sha256 "6f147a7fc24e7a263522b5eeb976ce944f7d6a49cbdf3229473f195db5523a25"
    sha256               arm64_golden_gate: "4e1168de5779c7ab7b93ea14e40bf4d8a44fde7ee3bab4b30961cea2f8309b42"
    sha256               arm64_tahoe:       "287056d84ce3faee83ab6cd8cabd667ac3e85e8037c4b16c89138987ba916756"
    sha256               arm64_sequoia:     "e07c144569c40d2ff81e1eaca0d02b235b7983527720a0e90c05bd83b104789d"
    sha256               arm64_linux:       "275271451296e6bb560e868d5bf90a5bb11fbbd6716992a8aeeb0e62b34ce925"
    sha256 cellar: :any, x86_64_linux:      "a2861bdfb42f5c22b8078ae03cad4f1717a4ea3d632e649e7ae52d25f1e7a25a"
  end

  depends_on "gettext" => :build
  depends_on "intltool" => :build
  depends_on "itstool" => :build
  depends_on "pkgconf" => :build

  depends_on "adwaita-icon-theme"
  depends_on "at-spi2-core"
  depends_on "cairo"
  depends_on "fribidi"
  depends_on "gdk-pixbuf"
  depends_on "glib"
  depends_on "goffice"
  depends_on "gtk+3"
  depends_on "libgsf"
  depends_on "libxml2"
  depends_on "pango"

  uses_from_macos "bison" => :build
  uses_from_macos "python" => :build
  uses_from_macos "perl"

  on_macos do
    depends_on "gettext"
    depends_on "harfbuzz"
  end

  on_linux do
    depends_on "perl-xml-parser" => :build
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    # ensures that the files remain within the keg
    inreplace "component/Makefile.in",
              "GOFFICE_PLUGINS_DIR = @GOFFICE_PLUGINS_DIR@",
              "GOFFICE_PLUGINS_DIR = @libdir@/goffice/@GOFFICE_API_VER@/plugins/gnumeric"

    system "./configure", "--disable-schemas-compile",
                          "--disable-silent-rules",
                          *std_configure_args
    system "make", "install"
  end

  post_install_steps do
    compile_gsettings_schemas
  end

  test do
    system bin/"gnumeric", "--version"
  end
end
