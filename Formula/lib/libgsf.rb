class Libgsf < Formula
  desc "I/O abstraction library for dealing with structured file formats"
  homepage "https://gitlab.gnome.org/GNOME/libgsf"
  url "https://download.gnome.org/sources/libgsf/1.14/libgsf-1.14.62.tar.xz"
  sha256 "2d6fa7887b7081e0391af6532c23c9cbb6d4ab10ee8bfe7f7ee503668dcc6de5"
  license "LGPL-2.1-only"
  compatibility_version 1

  bottle do
    manifest_sha256 "e51152956fee97d487350c5751bae3c3348e82c62757ebf9407982e28b843804"
    sha256 arm64_golden_gate: "00282a64f05e488d907e31bc8a232b02c0308ed9be712ae976652041bf18e85b"
    sha256 arm64_tahoe:       "7cfb1f91ff4dbc35374f2eac50bc1254ec4c7aa0139e3b435b3e26614bc3aade"
    sha256 arm64_sequoia:     "d2d5f92c37642e5e88b5d0ededede0fed9c9b895986bb637c9f76d57aff87872"
    sha256 arm64_linux:       "ed5cadaafddb42599351318fc2322d2eb1d07c293f0ef681b13dc98b3cba2ddd"
    sha256 x86_64_linux:      "936206ede839719af6ec5797761e36560d11a7d041414f870343f356f0110500"
  end

  head do
    url "https://github.com/GNOME/libgsf.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "gettext" => :build
    depends_on "gtk-doc" => :build
    depends_on "libtool" => :build
  end

  depends_on "pkgconf" => :build
  depends_on "glib"

  uses_from_macos "bzip2"
  uses_from_macos "libxml2"

  on_macos do
    depends_on "gettext"
  end

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    configure = build.head? ? "./autogen.sh" : "./configure"
    system configure, "--disable-silent-rules", *std_configure_args
    system "make", "install"
  end

  test do
    system bin/"gsf", "--help"
    (testpath/"test.c").write <<~C
      #include <gsf/gsf-utils.h>
      int main()
      {
          void
          gsf_init (void);
          return 0;
      }
    C
    system ENV.cc, "test.c", "-o", "test",
           "-I#{include}/libgsf-1",
           "-I#{formula_opt_include("glib")}/glib-2.0",
           "-I#{formula_opt_lib("glib")}/glib-2.0/include"
    system "./test"
  end
end
