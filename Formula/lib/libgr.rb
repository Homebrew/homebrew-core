class Libgr < Formula
  desc "GR framework: a graphics library for visualisation applications"
  homepage "https://gr-framework.org/"
  url "https://github.com/sciapp/gr/archive/refs/tags/v0.73.31.tar.gz"
  sha256 "98d04a6ae98798921685fa2dfe7c480d31d122df586de52a675f46d1c2d25ed5"
  license "MIT"

  bottle do
    manifest_sha256 "17095e279d1b529e4252ee1dc5f2ffcd28b2a79de9409a03b6bfba35ddd0f3a4"
    sha256 arm64_golden_gate: "8631d3aedc39b46172d60e8dee818ffa396dbeaef25a26d78848943b1e65b9aa"
    sha256 arm64_tahoe:       "014cd1f1cad9d800f43941b95e8a65a058aa69eec819a298aa1e64d1cd75eacb"
    sha256 arm64_sequoia:     "2a3327d95969d58e475d025912194bef29c37bcac2be242c3b3be218da41a45d"
    sha256 arm64_linux:       "01a07e01e8144f1d1b5c231413ecac7dc4c8c88d6043669543f4977e687361b4"
    sha256 x86_64_linux:      "b9927936e729dbbf2ea9f932d8011ca1a14c11e9fb04a4536bfedac8144f7369"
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
    depends_on "libglvnd"
    depends_on "libx11"
    depends_on "libxt"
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
