class Shivavg < Formula
  desc "OpenGL based ANSI C implementation of the OpenVG standard"
  homepage "https://sourceforge.net/projects/shivavg/"
  url "https://downloads.sourceforge.net/project/shivavg/ShivaVG/0.2.1/ShivaVG-0.2.1.zip"
  sha256 "9735079392829f7aaf79e02ed84dd74f5c443c39c02ff461cfdd19cfc4ae89c4"
  license "LGPL-2.1-or-later"

  bottle do
    manifest_sha256 "3a5de0cdc7041c6f2f4f73ce295d7d4aea1b0b0b21dcccc292920d69da6d4620"
    sha256 cellar: :any,                 arm64_golden_gate: "0a460053704534fec2f8b2bc7fb8fadf2015c29a3520626d5a41e2a644ae48df"
    sha256 cellar: :any,                 arm64_tahoe:       "0aaf1bb18c79c32a37185bca6b61d84f088d434be24e051128d48f6c8d4e779f"
    sha256 cellar: :any,                 arm64_sequoia:     "65aec8af6d55bd324b1590d4e29d30cc3a3da50c4492bb6f5dd0c8906bb0fd58"
    sha256 cellar: :any,                 arm64_sonoma:      "b6ef4461bec2d6b8a9e7e0cf2aaf02b7fc871bddcbf631318a4f7d7e5b1fa530"
    sha256 cellar: :any,                 arm64_ventura:     "b662c161700f2148a68a780888457dce0567614772e8aa441bde37a1f40ebc4c"
    sha256 cellar: :any,                 arm64_monterey:    "ba0da5a73889923ba7031099a70d0e69d683fbb90583b6c65d4335deb88323b0"
    sha256 cellar: :any,                 arm64_big_sur:     "8d928dc2b52759bad7394d50cc55b1b6d512fbbbba9fe902cb5e3296bd0e915a"
    sha256 cellar: :any,                 sonoma:            "1c8c3d89d312804881bb803c2e8d372af69035f4a4a66ee1a69dde8e531be29c"
    sha256 cellar: :any,                 ventura:           "0f6298f4a9c2aa7bb11d2b9d6a16a8c14a5699e333e41a167f356e7ae140b77c"
    sha256 cellar: :any,                 monterey:          "9c8b1b85cf294a3cbf74955d7b1f526069d8ddfaf239ecf1b62c21aaa4190675"
    sha256 cellar: :any,                 big_sur:           "2d89164bed390c7556dbf88d65bb25775ea17bc04e1e4bfb026792ef64fba6ed"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c0b735943a8d9d52d9089d252a1b7fb0d9aa4cb6630e24a284d082f0a29c6016"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "ae5c74db54f64e3a75e394cba457cd969612c741de20f12b5941af967db03470"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build

  on_linux do
    depends_on "freeglut" => :build
    depends_on "libglvnd" => [:build, :test]
    depends_on "mesa-glu" => [:build, :test]
  end

  # Apply upstream commit to fix build on Linux. Remove with next release.
  patch do
    url "https://github.com/Ecognize/ShivaVG/commit/fe3bb03d7b03591b26ab7c399f51edcd130f0f4e.patch?full_index=1"
    sha256 "f4eb595afb053eb0a093dcf50748b54e01eff729f4589f82deb8f6f2ce8f571b"
    type :unofficial
    resolves "https://github.com/Ecognize/ShivaVG/issues/12"
  end

  deny_network_access!

  def install
    system "/bin/sh", "autogen.sh"
    # Temporary Homebrew-specific work around for linker flag ordering problem in Ubuntu 16.04.
    # Remove after migration to 18.04.
    inreplace "configure", "$LDFLAGS conftest.$ac_ext", "conftest.$ac_ext $LDFLAGS" unless OS.mac?
    system "./configure", "--with-example-all=no", *std_configure_args
    system "make", "install"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <stdio.h>
      #include <vg/openvg.h>
      #ifdef __APPLE__
      #include <OpenGL/OpenGL.h>
      #else
      #include <EGL/egl.h>
      #include <EGL/eglext.h>
      #endif

      /* an offscreen GL context needs no display, so the test works headless */
      static int create_gl_context(void) {
      #ifdef __APPLE__
        CGLPixelFormatAttribute attrs[] = { kCGLPFAAllowOfflineRenderers, (CGLPixelFormatAttribute)0 };
        CGLPixelFormatObj pix;
        GLint npix;
        CGLContextObj ctx;
        return CGLChoosePixelFormat(attrs, &pix, &npix) == kCGLNoError && npix > 0 &&
               CGLCreateContext(pix, NULL, &ctx) == kCGLNoError && CGLSetCurrentContext(ctx) == kCGLNoError;
      #else
        PFNEGLGETPLATFORMDISPLAYEXTPROC get_display =
          (PFNEGLGETPLATFORMDISPLAYEXTPROC)eglGetProcAddress("eglGetPlatformDisplayEXT");
        EGLDisplay dpy = get_display(EGL_PLATFORM_SURFACELESS_MESA, EGL_DEFAULT_DISPLAY, NULL);
        if (dpy == EGL_NO_DISPLAY || !eglInitialize(dpy, NULL, NULL) || !eglBindAPI(EGL_OPENGL_API))
          return 0;
        EGLContext ctx = eglCreateContext(dpy, EGL_NO_CONFIG_KHR, EGL_NO_CONTEXT, NULL);
        return ctx != EGL_NO_CONTEXT && eglMakeCurrent(dpy, EGL_NO_SURFACE, EGL_NO_SURFACE, ctx);
      #endif
      }

      int main(void) {
        if (!create_gl_context()) return 1;
        if (vgCreateContextSH(64, 64) != VG_TRUE) return 2;
        printf("%s\\n", (const char *)vgGetString(VG_VENDOR));
        vgDestroyContextSH();
        return 0;
      }
    C

    flags = %W[-I#{include} -L#{lib} -lOpenVG]
    flags += if OS.mac?
      %w[-framework OpenGL -Wno-deprecated-declarations]
    else
      %W[
        -I#{formula_opt_include("libglvnd")} -L#{formula_opt_lib("libglvnd")}
        -L#{formula_opt_lib("mesa-glu")} -lEGL -lGLU -lGL
      ]
    end
    system ENV.cc, "test.c", "-o", "test", *flags
    assert_equal "Ivan Leben", shell_output("./test").strip
  end
end
