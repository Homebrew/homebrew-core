class Jasper < Formula
  desc "Library for manipulating JPEG-2000 images"
  homepage "https://ece.engr.uvic.ca/~frodo/jasper/"
  url "https://github.com/jasper-software/jasper/releases/download/version-4.3.1/jasper-4.3.1.tar.gz"
  sha256 "db46f2dd921728a445ecbe278b4e7e4781fd05fded093744474aadb02835f2ec"
  license "JasPer-2.0"
  compatibility_version 2

  livecheck do
    url :stable
    regex(/^version[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "bbe9a46301919e6c354742651628f11b5bb476b466d8a6decafcf63228b3d145"
    sha256 cellar: :any, arm64_golden_gate: "9c0087941c221df7231f28d9ba18ec802d43300d88f7be6b42cd400488539e22"
    sha256 cellar: :any, arm64_tahoe:       "d0f42e9680dadcff05f88611248ced26fc1ff5b44629090c90b25f09a6c33226"
    sha256 cellar: :any, arm64_sequoia:     "c246020287b5f21b0c2465aa5e8eaa71d37592cfa4d1c2deb88b19e024ad206e"
    sha256 cellar: :any, arm64_linux:       "b6fceded8c450828ae2c6309e100fc5de4f89f5773cf86063ee03b08db9d27c0"
    sha256 cellar: :any, x86_64_linux:      "ef70b0bfe69f231dab882c1b7046072a00c09e67c3349dc429a7c8e42ec98126"
  end

  depends_on "cmake" => :build
  depends_on "jpeg-turbo"

  deny_network_access!

  def install
    args = %w[
      -DJAS_ENABLE_DOC=OFF
      -DJAS_ENABLE_AUTOMATIC_DEPENDENCIES=OFF
    ]

    args << if OS.mac?
      # Make sure macOS's GLUT.framework is used, not XQuartz or freeglut
      # Reported to CMake upstream 4 Apr 2016 https://gitlab.kitware.com/cmake/cmake/issues/16045
      glut_lib = "#{MacOS.sdk_path}/System/Library/Frameworks/GLUT.framework"
      "-DGLUT_glut_LIBRARY=#{glut_lib}"
    else
      "-DJAS_ENABLE_OPENGL=OFF"
    end

    # Build in the parent of `buildpath` to avoid errors from upstream's in-source build detection.
    system "cmake", "-S", ".", "-B", "../build-shared", "-DJAS_ENABLE_SHARED=ON", *args, *std_cmake_args
    system "cmake", "--build", "../build-shared"
    system "cmake", "--install", "../build-shared"

    system "cmake", "-S", ".", "-B", "../build-static", "-DJAS_ENABLE_SHARED=OFF", *args, *std_cmake_args
    system "cmake", "--build", "../build-static"
    lib.install "../build-static/src/libjasper/libjasper.a"

    # Move the build directories into `buildpath` so Homebrew captures log files properly.
    buildpath.install ["../build-shared", "../build-static"]

    # Avoid rebuilding dependents that hard-code the prefix.
    inreplace lib/"pkgconfig/jasper.pc", prefix, opt_prefix
  end

  test do
    system bin/"jasper", "--input", test_fixtures("test.jpg"),
                         "--output", "test.bmp"
    assert_path_exists testpath/"test.bmp"
  end
end
