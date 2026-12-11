class Libgr < Formula
  desc "GR framework: a graphics library for visualisation applications"
  homepage "https://gr-framework.org/"
  url "https://github.com/sciapp/gr/archive/refs/tags/v0.73.29.tar.gz"
  sha256 "e9637403399e8d9a542392b3ba8da2197536198fa859b0436a587882cc6097e9"
  license "MIT"

  bottle do
    manifest_sha256 "a50b043500e3477618ac95a169f4606972667de3f3bff2fe3d7b9578bd39627b"
    sha256 arm64_golden_gate: "f00c843a0141c4a4b248c8acf32dba5056076271efd5e2684eefcf336d6fa2cc"
    sha256 arm64_tahoe:       "6d63a8e1dfd50a40d1ced85591d16fb48b4d0b938b559c11d5b70cd56bd16c30"
    sha256 arm64_sequoia:     "8c942f3565584df5f512ec2876f44049bf67b820cbab4505635342714d7cc5fd"
    sha256 arm64_linux:       "752ae6fd40b366b5d40b833c5392e85bd56922abcf89e6b360a748d0d35346fe"
    sha256 x86_64_linux:      "196a8c1fc1eb4a7e05024dc58b600ac50a338c431a24de9e6980044fe2ecc27a"
  end

  depends_on "cmake" => :build
  depends_on "cairo"
  depends_on "ffmpeg"
  depends_on "freetype"
  depends_on "glfw"
  depends_on "jpeg-turbo"
  depends_on "libpng"
  depends_on "libtiff"
  depends_on "pixman"
  depends_on "qhull"
  depends_on "qtbase"
  depends_on "zeromq"

  on_linux do
    depends_on "libx11"
    depends_on "libxt"
    depends_on "mesa"
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", "-DGR_PREFER_XCODEBUILD=OFF",
                                              "-DCMAKE_INSTALL_RPATH=#{rpath}",
                                              *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <stdio.h>
      #include <gr.h>

      int main(void) {
          gr_opengks();
          gr_openws(1, "test.png", 140);
          gr_activatews(1);
          double x[] = {0, 0.2, 0.4, 0.6, 0.8, 1.0};
          double y[] = {0.3, 0.5, 0.4, 0.2, 0.6, 0.7};
          gr_polyline(6, x, y);
          gr_axes(gr_tick(0, 1), gr_tick(0, 1), 0, 0, 1, 1, -0.01);
          gr_updatews();
          gr_emergencyclosegks();
          return 0;
      }
    C

    system ENV.cc, "test.c", "-o", "test", "-I#{include}", "-L#{lib}", "-lGR"
    system "./test"

    assert_path_exists testpath/"test.png"
  end
end
