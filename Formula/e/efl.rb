class Efl < Formula
  desc "Enlightenment Foundation Libraries"
  homepage "https://www.enlightenment.org"
  url "https://download.enlightenment.org/rel/libs/efl/efl-1.29.1.tar.xz"
  sha256 "e0d06d2cea776d44b21b19213f8ceaad2c6947f9aa67046f7838d9d8803c49ab"
  license all_of: ["GPL-2.0-only", "LGPL-2.1-only", "BSD-2-Clause", "FTL", "zlib-acknowledgement"]

  livecheck do
    url "https://download.enlightenment.org/rel/libs/efl/"
    regex(/href=.*?efl[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "ff137867941d7f2b3ae12ad57f895d2a6860474579dddaaad441609179a33434"
    sha256 arm64_golden_gate: "12e481fde4fd8fc56d93dcaf9215987333a8c7d77ed3e7d7e503405f2cc3afdd"
    sha256 arm64_tahoe:       "5455abdb15f5f3ff9d1f5180087cfdb5df04f6b67f011756fbec7d92660aabc6"
    sha256 arm64_sequoia:     "af32dd102844748ce5e988771600d8231dda47388c10780ed9c183d58cb37311"
    sha256 arm64_linux:       "b56b7daf4543efd952ec3c258de5f6b9219c8641df4627edc475e90d2be55805"
    sha256 x86_64_linux:      "61fc88c73cdff0ab2c57a3ebc2d2a7b90cea8eaf2d810efed83cfafe3f25341e"
  end

  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build
  depends_on "bullet"
  depends_on "cairo"
  depends_on "dbus"
  depends_on "fontconfig"
  depends_on "freetype"
  depends_on "fribidi"
  depends_on "gettext"
  depends_on "giflib"
  depends_on "glib"
  depends_on "gstreamer"
  depends_on "harfbuzz"
  depends_on "jpeg-turbo"
  depends_on "libpng"
  depends_on "libraw"
  depends_on "librsvg"
  depends_on "libsndfile"
  depends_on "libspectre"
  depends_on "libtiff"
  depends_on "luajit"
  depends_on "lz4"
  depends_on "openjpeg"
  depends_on "openssl@4"
  depends_on "poppler"
  depends_on "pulseaudio"
  depends_on "shared-mime-info"
  depends_on "webp"

  on_macos do
    depends_on "gdk-pixbuf"
    depends_on "little-cms2"
  end

  on_linux do
    depends_on "libglvnd"
    depends_on "zlib-ng-compat"
  end

  # Fix build on macOS where OpenGL headers lack `glGetShaderPrecisionFormat`
  patch :DATA

  deny_network_access!

  def install
    args = %w[
      -Davahi=false
      -Dbuild-examples=false
      -Dbuild-tests=false
      -Dembedded-lz4=false
      -Deeze=false
      -Dglib=true
      -Dinput=false
      -Dlibmount=false
      -Dopengl=full
      -Dphysics=true
      -Dpipewire=false
      -Dsystemd=false
      -Dv4l2=false
      -Dx11=false
      -Dlua-interpreter=luajit
    ]
    args << "-Dcocoa=true" if OS.mac?

    # Install in our Cellar - not dbus's
    inreplace "dbus-services/meson.build", "dep.get_variable(pkgconfig : 'session_bus_services_dir')",
                                           "'#{share}/dbus-1/services'"

    system "meson", "setup", "build", *args, *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"
  end

  post_install_steps do
    update_mime_database
  end

  test do
    system bin/"edje_cc", "-V"
    system bin/"eet", "-V"
  end
end
__END__
--- a/src/modules/evas/engines/gl_generic/evas_ector_gl_span_shader.c
+++ b/src/modules/evas/engines/gl_generic/evas_ector_gl_span_shader.c
@@ -291,8 +291,14 @@ _span_fragment_highp_supported(void)
 
    if (_span_fs_highp >= 0) return _span_fs_highp;
 
+#ifdef GL_HIGH_FLOAT
    glGetShaderPrecisionFormat(GL_FRAGMENT_SHADER, GL_HIGH_FLOAT,
                               range, &precision);
+#else
+   // macOS's legacy GL headers lack the ES2 precision query, and desktop GL
+   // always supports fragment highp.
+   range[0] = range[1] = precision = 1;
+#endif
    _span_fs_highp = ((range[0] != 0) || (range[1] != 0) || (precision != 0)) ? 1 : 0;
    if (!_span_fs_highp)
      INF("span shader: fragment highp unsupported, falling back to mediump");
