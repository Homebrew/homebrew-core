class Libsoup < Formula
  desc "HTTP client/server library for GNOME"
  homepage "https://wiki.gnome.org/Projects/libsoup"
  url "https://download.gnome.org/sources/libsoup/3.8/libsoup-3.8.2.tar.xz"
  sha256 "9e15633566bf262f052a7cd5b873538df83477b966ac5c7ca9705b2d0bad9570"
  license "LGPL-2.0-or-later"
  compatibility_version 1

  bottle do
    manifest_sha256 "654194ef785077871d3eace49dad3d201c5c7f4585fa6c71e9c5c2a3fe94d7bd"
    sha256               arm64_golden_gate: "87b50879a63e0aa927da2ed6e7b3e27ae48101fc099e1038c0defdf0accc92b5"
    sha256               arm64_tahoe:       "a86a905cb776ad1ab9dcd5d806cdeb16867221a6b4ba33f4c4692c4afe79d5fe"
    sha256               arm64_sequoia:     "61ae75b78967914e4aaf73902088b0fdde886115d7361c06462fa7aa79852e6c"
    sha256 cellar: :any, arm64_linux:       "2a481451770113a69e3918e2d0bfa450539f7a13dcd3897fa50473d1d3db7893"
    sha256 cellar: :any, x86_64_linux:      "fd54adaa1110569bfa79076fce470b26e8ada4e1af9206d4f820071ce1e0100f"
  end

  depends_on "gobject-introspection" => :build
  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => [:build, :test]
  depends_on "vala" => :build

  depends_on "glib"
  depends_on "glib-networking" => :no_linkage
  depends_on "libnghttp2"
  depends_on "libpsl"
  depends_on "sqlite"
  depends_on "zstd"

  uses_from_macos "python" => :build
  uses_from_macos "krb5"

  on_macos do
    depends_on "gettext"
  end

  on_linux do
    depends_on "brotli"
    depends_on "zlib-ng-compat"
  end

  allow_network_access! :test

  def install
    system "meson", "setup", "build", *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"
  end

  test do
    # if this test start failing, the problem might very well be in glib-networking instead of libsoup
    (testpath/"test.c").write <<~C
      #include <libsoup/soup.h>

      int main(int argc, char *argv[]) {
        SoupMessage *msg = soup_message_new(SOUP_METHOD_GET, "https://brew.sh");
        SoupSession *session = soup_session_new();
        GError *error = NULL;
        GBytes *bytes = soup_session_send_and_read(session, msg, NULL, &error); // blocks

        if(error) {
          g_error_free(error);
          return 1;
        }

        g_object_unref(msg);
        g_object_unref(session);
        return 0;
      }
    C

    flags = shell_output("pkgconf --cflags --libs libsoup-3.0").chomp.split
    system ENV.cc, "test.c", "-o", "test", *flags
    system "./test"
  end
end
