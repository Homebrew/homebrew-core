class Jasper < Formula
  desc "Library for manipulating JPEG-2000 images"
  homepage "https://ece.engr.uvic.ca/~frodo/jasper/"
  url "https://github.com/jasper-software/jasper/releases/download/version-4.3.0/jasper-4.3.0.tar.gz"
  sha256 "c7f3f2678696fd9479c10ccacc3d8239993a11d9d5e909f9e1b93a20298802f1"
  license "JasPer-2.0"
  compatibility_version 2

  livecheck do
    url :stable
    regex(/^version[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "d3b0c7e270bc75796820b7669a813d32ef20d8c27a950836f11730ea57b09347"
    sha256 cellar: :any, arm64_golden_gate: "3e5b142ffec9bd0ae37b48adbbf6a6e955047d451f1f9095bfcbbf9817851539"
    sha256 cellar: :any, arm64_tahoe:       "f60c5a56011967e6bc96896a6f432357ea6b9c4fce4a49e7b563d02d0e4b8468"
    sha256 cellar: :any, arm64_sequoia:     "8a8255a7467d044946206419356303e09d4139f26fd3434f0add10fdad89f4c0"
    sha256 cellar: :any, arm64_linux:       "abde09855d4e79672ec4a0a27e6092a9dd5cedae661ef0329595eb0f43e12dd6"
    sha256 cellar: :any, x86_64_linux:      "7dafa899c70ceca6437f3dfe06f11c08719746c98a27ab7d9cd7c1b3c4d4fa5c"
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
