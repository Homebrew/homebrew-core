class Freeglut < Formula
  desc "Open-source alternative to the OpenGL Utility Toolkit (GLUT) library"
  homepage "https://freeglut.sourceforge.net/"
  url "https://github.com/freeglut/freeglut/releases/download/v3.8.0/freeglut-3.8.0.tar.gz"
  sha256 "674dcaff25010e09e450aec458b8870d9e98c46f99538db457ab659b321d9989"
  license "MIT"
  compatibility_version 1

  bottle do
    rebuild 2
    manifest_sha256 "3e3c837523ba02426609c91fa106231db17e56fcd5dd9e04d7c874c010529f23"
    sha256 cellar: :any, arm64_golden_gate: "c76aa24fa8d2af54fe63cf9e0ba7a1d83cb743451fd7f613c03449f531b96772"
    sha256 cellar: :any, arm64_tahoe:       "a304242f9e2868bb075c916c6f7446238937df4d21efbc558cd2db93c659e5da"
    sha256 cellar: :any, arm64_sequoia:     "23364700babe077d57d2ecd95f60fbda60a38bc567d6ecfb34fd0fd3fd096a2e"
    sha256 cellar: :any, arm64_linux:       "1e3b045d6fab5e79aa0ffdf850031310577184342568a3663d15b635a81151ea"
    sha256 cellar: :any, x86_64_linux:      "9746ae9125b01c3875901bed9ad95fc5aadd5f383a01f6f8020bca169fef4d24"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :test
  depends_on "libx11"
  depends_on "libxi"
  depends_on "libxrandr"
  depends_on "libxxf86vm"

  on_macos do
    depends_on "mesa"
  end

  on_linux do
    depends_on "libglvnd"
    depends_on "mesa-glu"
  end

  resource "init_error_func.c", :test do
    url "https://raw.githubusercontent.com/dcnieho/FreeGLUT/c63102d06d09f8a9d4044fd107fbda2034bb30c6/freeglut/freeglut/progs/demos/init_error_func/init_error_func.c"
    sha256 "74ff9c3f722043fc617807f19d3052440073b1cb5308626c1cefd6798a284613"
  end

  allow_network_access! :test

  def install
    args = %w[-DFREEGLUT_BUILD_DEMOS=OFF]

    # TODO: Switch to Cocoa/OpenGL.framework when no longer experimental
    # See https://github.com/freeglut/freeglut/blob/master/README.macos
    if OS.mac?
      args += %W[
        -DOPENGL_INCLUDE_DIR=#{formula_opt_include("mesa")}
        -DOPENGL_gl_LIBRARY=#{formula_opt_lib("mesa")}/#{shared_library("libGL")}
      ]
    end

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    resource("init_error_func.c").stage(testpath)
    flags = shell_output("pkgconf --cflags --libs glut gl xext x11").chomp.split
    system ENV.cc, "init_error_func.c", "-o", "init_error_func", *flags
    assert_match "Entering user defined error handler", shell_output("./init_error_func 2>&1", 1)
  end
end
