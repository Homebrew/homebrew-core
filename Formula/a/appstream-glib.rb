class AppstreamGlib < Formula
  desc "Helper library for reading and writing AppStream metadata"
  homepage "https://github.com/hughsie/appstream-glib"
  url "https://github.com/hughsie/appstream-glib/archive/refs/tags/appstream_glib_0_8_4.tar.gz"
  sha256 "19798c8fbd2734554848817e52ef351d21253b1df9fff288b7cf91c10618415d"
  license "LGPL-2.1-or-later"
  compatibility_version 1

  livecheck do
    url :stable
    regex(/^appstream_glib[._-]v?(\d+(?:[._]\d+)+)$/i)
    strategy :git do |tags, regex|
      tags.filter_map { |tag| tag[regex, 1]&.tr("_", ".") }
    end
  end

  bottle do
    rebuild 1
    manifest_sha256 "527555faf1832b5ce841e74084fb7eb495e41fd83f5afbb5656223734044a713"
    sha256 cellar: :any, arm64_golden_gate: "5aee0f1404a8b0f1d9da5762c1a3ef7f430ecbd11a2f63390abcb113167e37db"
    sha256 cellar: :any, arm64_tahoe:       "645384d26f858fb40be166ab787c18df7f0eadb26fb52577894f6791ef977ed5"
    sha256 cellar: :any, arm64_sequoia:     "14c205ceeff9b25f4a633fa280c3634d529a668c851bc585f3c422f4d813f855"
    sha256 cellar: :any, arm64_linux:       "fef803883878a5fca651098e2a472256972d86013c88347521b4704974700424"
    sha256 cellar: :any, x86_64_linux:      "d24fac328f8547fd7f9fa690a8aae61cd88e98e696812e197d6b2f068d3c863a"
  end

  depends_on "docbook" => :build
  depends_on "docbook-xsl" => :build
  depends_on "gobject-introspection" => :build
  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => [:build, :test]
  depends_on "gdk-pixbuf"
  depends_on "glib"
  depends_on "json-glib"
  depends_on "libarchive"

  uses_from_macos "gperf" => :build
  uses_from_macos "curl"

  on_macos do
    depends_on "gettext"
  end

  on_linux do
    depends_on "libuuid"
  end

  deny_network_access!

  def install
    # Find our docbook catalog
    ENV["XML_CATALOG_FILES"] = "#{etc}/xml/catalog"

    system "meson", "setup", "build", "-Dbuilder=false", "-Drpm=false", "-Ddep11=false", *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <appstream-glib.h>

      int main(int argc, char *argv[]) {
        AsScreenshot *screen_shot = as_screenshot_new();
        g_assert_nonnull(screen_shot);
        return 0;
      }
    C

    ENV.prepend_path "PKG_CONFIG_PATH", formula_opt_lib("libarchive")/"pkgconfig"
    flags = shell_output("pkgconf --cflags --libs appstream-glib").chomp.split
    system ENV.cc, "test.c", "-o", "test", *flags
    system "./test"
    system bin/"appstream-util", "--help"
  end
end
