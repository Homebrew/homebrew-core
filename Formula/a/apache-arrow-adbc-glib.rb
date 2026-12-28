class ApacheArrowAdbcGlib < Formula
  desc "GLib bindings for Apache Arrow ADBC"
  homepage "https://arrow.apache.org/adbc"
  url "https://www.apache.org/dyn/closer.lua?path=arrow/apache-arrow-adbc-25/apache-arrow-adbc-25.tar.gz"
  sha256 "de2910f951eeb3c57d882e621a32d133580cc6b0ad01ac25056f4ac709b8b2c0"
  license "Apache-2.0"
  revision 1
  head "https://github.com/apache/arrow-adbc.git", branch: "main"

  livecheck do
    formula "apache-arrow-adbc"
  end

  bottle do
    manifest_sha256 "912ea6c9a97f9fe8dfb623fb746d1c4051cdf48e75a0c8633cb414ce5626ca4d"
    sha256 cellar: :any, arm64_golden_gate: "bc50f6c72d4878479d1bff6251bbfaa0b8fe90d3ed8c79798c06d33d580817e8"
    sha256 cellar: :any, arm64_tahoe:       "9684bf30a7bc24754377cadc95d87ee4c3413a5d111e8ca19b51d00987fd96f2"
    sha256 cellar: :any, arm64_sequoia:     "447e3a65f96b3d0289b8f76ea3c8824848fa8eed195019d87da0cff1aff9841e"
    sha256 cellar: :any, arm64_linux:       "9c2a7d5bec02204d4019060c858b5988aac193806cae88ae68162a0e998987de"
    sha256 cellar: :any, x86_64_linux:      "0a5ae38e08b2b9971ad2c8171c37664e17dcae4c4bbef5c640cea4928ca48494"
  end

  depends_on "gobject-introspection" => :build
  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => [:build, :test]
  depends_on "apache-arrow-adbc"
  depends_on "apache-arrow-glib"
  depends_on "glib"

  deny_network_access!

  def install
    system "meson", "setup", "build", "glib", *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <adbc-glib/adbc-glib.h>
      int main(void) {
        GError *error = NULL;
        GADBCDatabase *database = gadbc_database_new(&error);
        if (database) {
          g_object_unref(database);
        }
        return error ? 1 : 0;
      }
    C

    flags = shell_output("pkgconf --cflags --libs adbc-glib gobject-2.0").chomp.split
    system ENV.cc, "test.c", "-o", "test", *flags
    system "./test"
  end
end
