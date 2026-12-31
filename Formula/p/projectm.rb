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
    rebuild 1
    manifest_sha256 "415a64a5bd7a6db2f5b635039b121dbecd78cbc9d29ca08dd1584eea55312b1f"
    sha256 arm64_golden_gate: "de07c306c5d20c8e02b2b2fc15fefa9ef83ace62d728afc916c7aaa18dd29ea9"
    sha256 arm64_tahoe:       "a4fd7ffd52689222c5829dd51cb3a51852020c6c5d0b778b4bd363fc5a7f5fff"
    sha256 arm64_sequoia:     "e3ac0ed4fe6035cd3e3097a341b49fd55abbfe7c28ed5223d4ca697d540590e7"
    sha256 arm64_linux:       "672ee96daafe704b59b7f2367bc86ffe8b22db442a32c8fd81c610591ddf3d13"
    sha256 x86_64_linux:      "09806e4e4060f5e24bdd07326d3c7875f9b45d99c5a9e542544222101bb2c885"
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
