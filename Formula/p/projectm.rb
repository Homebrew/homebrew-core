class Projectm < Formula
  desc "Milkdrop-compatible music visualizer"
  homepage "https://github.com/projectM-visualizer/projectm"
  url "https://github.com/projectM-visualizer/projectm/releases/download/v3.1.12/projectM-3.1.12.tar.gz"
  sha256 "b6b99dde5c8f0822ae362606a0429628ee478f4ec943a156723841b742954707"
  license "LGPL-2.1-or-later"
  compatibility_version 1

  livecheck do
    url :stable
    regex(/^v?(\d+(?:[.-]\d+)+)$/i)
    strategy :github_releases do |json, regex|
      json.map do |release|
        next if release["draft"] || release["prerelease"]

        # Skip `libprojectM` releases
        next if release["name"]&.match?(/^libprojectM/i)

        match = release["tag_name"]&.match(regex)
        next if match.blank?

        match[1]
      end
    end
  end

  bottle do
    manifest_sha256 "3428abb430f1cf5ffd269eb13bc3ba033870fa779c02c76f5389b3480ed8ba41"
    sha256 arm64_golden_gate: "34f9f39ee0b018df19e8599da0894dbc591281d1d227732b0798e7bb5bad927e"
    sha256 arm64_tahoe:       "7f0815b03bcecd38afe7c9a8750a0822d9a17646c7e92f420e0fedb096c2709c"
    sha256 arm64_sequoia:     "a579de759ddbc2ca8b39a3dfc1cd7d2b936369790efaeda1c59efdbd63db5b2f"
    sha256 arm64_sonoma:      "a854f24612ce8bd9456d71f42d0e02bdca89fe39e4d8a4009f56f06536255f72"
    sha256 arm64_ventura:     "f3f6b5e3b0d40bcc55658e7f06f16ae49eb4cdc449772b5dc526a84e40c965e0"
    sha256 arm64_monterey:    "a8dae00eb95d2123fda97a19085933944cc35cc1bb2eceaad0b2bb8555e4f961"
    sha256 arm64_big_sur:     "4124ed10310e00ab4d706dcf40814adf0497af26cc95733aec708b82f4aaeced"
    sha256 sonoma:            "22a8e128f8a99fa09e7b99ad12cdb6da037e9417beb4f6ae4a712ed096d7f214"
    sha256 ventura:           "68f9b93a6f6abef42c42bbcc8a70be06fb9845bf1caa5b68cd7e14beba13ca5f"
    sha256 monterey:          "473cd386b1daec76f796cffff2c29b6b6cc57f749a517f91cc5466a7ccc2fd81"
    sha256 big_sur:           "c8ece4df06966643cf9aaae5f31610b98eaacddbfb7b0e56b21531d5e2f8f1a5"
    sha256 arm64_linux:       "c3813a64b58332351ad6fe801cd1ede4ac96bdc17d6eaae7937571e149f6a253"
    sha256 x86_64_linux:      "05caf42b3d5a023b4c22e2f51e7699645cc5077fbd37c7c27f1f8260025d608b"
  end

  head do
    url "https://github.com/projectM-visualizer/projectm.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "libtool" => :build
  end

  depends_on "pkgconf" => [:build, :test]
  depends_on "sdl2-compat"

  on_linux do
    depends_on "mesa" => :test
    depends_on "libglvnd"
  end

  deny_network_access!

  def install
    system "./configure", "--disable-silent-rules", *std_configure_args
    system "make", "install"
  end

  test do
    assert_path_exists prefix/"share/projectM/config.inp"
    assert_path_exists prefix/"share/projectM/presets"

    (testpath/"test.cpp").write <<~CPP
      #include <libprojectM/projectM.hpp>
      #include <stdio.h>
      #ifdef __APPLE__
      #include <OpenGL/OpenGL.h>
      #else
      #include <EGL/egl.h>
      #include <EGL/eglext.h>
      #endif

      // an offscreen GL context needs no display, so the test works in headless CI
      static bool createGLContext()
      {
      #ifdef __APPLE__
        CGLPixelFormatAttribute attrs[] = { kCGLPFAAllowOfflineRenderers, (CGLPixelFormatAttribute)0 };
        CGLPixelFormatObj pix;
        GLint npix;
        CGLContextObj ctx;
        return CGLChoosePixelFormat(attrs, &pix, &npix) == kCGLNoError && npix > 0 &&
               CGLCreateContext(pix, NULL, &ctx) == kCGLNoError && CGLSetCurrentContext(ctx) == kCGLNoError;
      #else
        PFNEGLGETPLATFORMDISPLAYEXTPROC getPlatformDisplay =
            (PFNEGLGETPLATFORMDISPLAYEXTPROC)eglGetProcAddress("eglGetPlatformDisplayEXT");
        EGLDisplay dpy = getPlatformDisplay(EGL_PLATFORM_SURFACELESS_MESA, EGL_DEFAULT_DISPLAY, NULL);
        if (dpy == EGL_NO_DISPLAY || !eglInitialize(dpy, NULL, NULL) || !eglBindAPI(EGL_OPENGL_API))
          return false;
        EGLContext ctx = eglCreateContext(dpy, EGL_NO_CONFIG_KHR, EGL_NO_CONTEXT, NULL);
        return ctx != EGL_NO_CONTEXT && eglMakeCurrent(dpy, EGL_NO_SURFACE, EGL_NO_SURFACE, ctx);
      #endif
      }

      int main()
      {
        if (!createGLContext())
        {
          fprintf(stderr, "GL context init failed");
          return 1;
        }

        auto *settings = new projectM::Settings();
        auto *pm = new projectM(*settings, projectM::FLAG_DISABLE_PLAYLIST_LOAD);
        pm->renderFrame();

        // if we get this far without crashing we're in good shape
        return 0;
      }
    CPP
    egl_package = "egl" if OS.linux?
    flags = shell_output("pkgconf libprojectM #{egl_package} --cflags --libs").split
    flags += %w[-framework OpenGL -Wno-deprecated-declarations] if OS.mac?
    system ENV.cxx, "-std=c++11", "test.cpp", "-o", "test", *flags
    system "./test"
  end
end
