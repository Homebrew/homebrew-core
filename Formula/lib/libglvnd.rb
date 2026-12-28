class Libglvnd < Formula
  desc "GL Vendor-Neutral Dispatch library"
  homepage "https://gitlab.freedesktop.org/glvnd/libglvnd"
  url "https://gitlab.freedesktop.org/-/project/4399/uploads/520c593669a402f6d5f108dd775f5d50/libglvnd-1.7.1.tar.gz"
  sha256 "fc9b8352db621bfa16ae51bcc33f191add9ba1b8390c420be9f77285a83c4f47"
  # Main license is close to "MIT-Khronos-old" but rather than 3rd paragraph states:
  # "Any additions, deletions, or changes to the original source files
  #  must be clearly indicated in accompanying documentation."
  license all_of: [
    :cannot_represent,
    "MIT",          # X.Org, Mesa, cJSON
    "BSD-1-Clause", # uthash
  ]
  compatibility_version 1
  head "https://gitlab.freedesktop.org/glvnd/libglvnd.git", branch: "master"

  bottle do
    rebuild 1
    manifest_sha256 "655af2952b704ccc44505c365bf34b99d44690f95a022df9f9552d2f5a3068d1"
    sha256 arm64_linux:  "385b9de4f76e4c7b4d2d1c30ca01d97955f135679d6f2d6a0f75f401e291cd69"
    sha256 x86_64_linux: "9afe25c3289808b884b85492f30e68a7e3ed88d8393ea24c4f90821f48f2b2a8"
  end

  depends_on "libxext" => :build
  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => [:build, :test]
  depends_on "xorgproto" => :build
  depends_on "libx11"
  depends_on :linux

  skip_clean "share/glvnd/egl_vendor.d"

  # These used to be provided by `mesa`
  link_overwrite "include/EGL/*", "include/GL/*", "include/GLES/*",
                 "include/GLES2/*", "include/GLES3/*", "include/KHR/*"
  link_overwrite "lib/libEGL.so*", "lib/libGL.so*", "lib/libGLESv1_CM.so*", "lib/libGLESv2.so*"
  link_overwrite "lib/pkgconfig/egl.pc", "lib/pkgconfig/gl.pc", "lib/pkgconfig/glesv1_cm.pc",
                 "lib/pkgconfig/glesv2.pc", "lib/pkgconfig/glx.pc"

  resource "glxgears.c", :test do
    url "https://gitlab.freedesktop.org/mesa/demos/-/raw/mesa-demos-9.0.0/src/xdemos/glxgears.c"
    sha256 "344a03aff01708350d90603fd6b841bccd295157670f519b459bbf3874acf847"

    livecheck do
      url "https://gitlab.freedesktop.org/mesa/demos.git"
    end
  end

  resource "gl_wrap.h", :test do
    url "https://gitlab.freedesktop.org/mesa/demos/-/raw/mesa-demos-9.0.0/src/util/gl_wrap.h"
    sha256 "41f5a84f8f5abe8ea2a21caebf5ff31094a46953a83a738a19e21c010c433c88"

    livecheck do
      url "https://gitlab.freedesktop.org/mesa/demos.git"
    end
  end

  deny_network_access!

  def install
    # Add system vendor directories to default search path
    system_dirs = ["/etc/glvnd/egl_vendor.d", "/usr/share/glvnd/egl_vendor.d"].join(":")
    inreplace "src/EGL/meson.build", /(-DDEFAULT_EGL_VENDOR_CONFIG_DIRS="@0@)"/, "\\1:#{system_dirs}\""

    system "meson", "setup", "build", "-Dsysconfdir=#{etc}", *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"

    inreplace lib.glob("pkgconfig/*.pc"), prefix.realpath, opt_prefix

    # Find EGL ICDs installed by other formulae, e.g. Mesa
    (share/"glvnd").install_symlink HOMEBREW_PREFIX/"share/glvnd/egl_vendor.d"

    # Workaround to allow brew to record binary_relocation_files as directory needs to exist
    (prefix/"etc/glvnd/egl_vendor.d").mkpath
    touch prefix/"etc/glvnd/egl_vendor.d/.keepme"
  end

  def caveats
    "If your system lacks EGL or GLX, then you may want to `brew install mesa`"
  end

  test do
    %w[glxgears.c gl_wrap.h].each { |r| resource(r).stage(testpath) }
    flags = shell_output("pkgconf --cflags --libs gl x11").chomp.split
    system ENV.cc, "glxgears.c", "-o", "gears", *flags, "-lm"
  end
end
