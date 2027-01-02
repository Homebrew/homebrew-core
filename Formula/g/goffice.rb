class Goffice < Formula
  desc "Gnumeric spreadsheet program"
  homepage "https://gitlab.gnome.org/GNOME/goffice"
  url "https://download.gnome.org/sources/goffice/0.10/goffice-0.10.64.tar.xz"
  sha256 "1c85098864d3a7b44d021fcd4d8d9c6af04416d2df82dd3e20603013309f4d53"
  license any_of: ["GPL-3.0-only", "GPL-2.0-only"]
  compatibility_version 1

  bottle do
    manifest_sha256 "2afe834ae2d731b839f36ba26bd999cd4f2bec0b75f9bde4c867f6d8a542aad9"
    sha256 arm64_golden_gate: "18f152109861765ead10732ab3368263acc9ac442e8676fb4d43d1b06c9c57b8"
    sha256 arm64_tahoe:       "e4618ea0599dc007b6fb2d69a9db5fe5d9aba3603284bae0b4bdeb7dd2fd57d1"
    sha256 arm64_sequoia:     "0de569b582ea3d9612ec2c8f905b08e325fa14af62360059cc243c813af97dc3"
    sha256 arm64_linux:       "c54573e89e14013c568adca2d6f84c3a2012d2df9407b0e76960b724f260cc00"
    sha256 x86_64_linux:      "c21e2fc5678659eab66267f5360aa970f1fb5c4b4e628898e494ab16f1326349"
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
