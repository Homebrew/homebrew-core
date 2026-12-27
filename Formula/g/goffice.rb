class Goffice < Formula
  desc "Gnumeric spreadsheet program"
  homepage "https://gitlab.gnome.org/GNOME/goffice"
  url "https://download.gnome.org/sources/goffice/0.10/goffice-0.10.63.tar.xz"
  sha256 "ccadf51f861084571c2d3507a0d0ece45a399bfeae4a6cad8201ee1c0ebf2cce"
  license any_of: ["GPL-3.0-only", "GPL-2.0-only"]
  compatibility_version 1

  bottle do
    manifest_sha256 "49a50c97fc0033d59ac11d7d3cd65f993ca5ac9fdce946a063b375bb90fc643d"
    sha256 arm64_golden_gate: "06386735dfc4ccb1d4328e5e5fe051f79cc2fb9b8ba7081ed18f4af0191cc77a"
    sha256 arm64_tahoe:       "c143378d173609f7b662a7e00fd3cd4e686c7eed1f23bda154f077dc91a30724"
    sha256 arm64_sequoia:     "15c44562bdd18d8bdd4fdf7bb8c78936c0de00ea5c1e853496fb9ec4fa1b237f"
    sha256 arm64_linux:       "9ccd09212156799386b4046b92e635f01d42e13bb16920f22645d28ff636c3a9"
    sha256 x86_64_linux:      "44978a872cc9a4ad3835999bb51d5a41b9d9f4e2e51e77b9a829f470dc852801"
  end

  head do
    url "https://gitlab.gnome.org/GNOME/goffice.git", branch: "master"
    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "gtk-doc" => :build
    depends_on "libtool" => :build
  end

  depends_on "gettext" => :build
  depends_on "intltool" => :build
  depends_on "pkgconf" => [:build, :test]

  depends_on "at-spi2-core"
  depends_on "cairo"
  depends_on "gdk-pixbuf"
  depends_on "glib"
  depends_on "gtk+3"
  depends_on "libgsf"
  depends_on "librsvg"
  depends_on "pango"

  uses_from_macos "perl" => :build
  uses_from_macos "python" => :build
  uses_from_macos "libxml2"
  uses_from_macos "libxslt"

  on_macos do
    depends_on "gettext"
    depends_on "harfbuzz"
  end

  on_linux do
    depends_on "perl-xml-parser" => :build
  end

  deny_network_access!

  def install
    configure = build.head? ? "./autogen.sh" : "./configure"
    system configure, "--disable-silent-rules", *std_configure_args
    system "make", "install"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <goffice/goffice.h>
      int main() {
        libgoffice_init();
        libgoffice_shutdown();
        return 0;
      }
    C

    flags = shell_output("pkgconf --cflags --libs libgoffice-#{version.major_minor}").strip.split
    system ENV.cc, "test.c", "-o", "test", *flags
    system "./test"
  end
end
