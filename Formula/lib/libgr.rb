class Libgr < Formula
  desc "GR framework: a graphics library for visualisation applications"
  homepage "https://gr-framework.org/"
  url "https://github.com/sciapp/gr/archive/refs/tags/v0.73.31.tar.gz"
  sha256 "98d04a6ae98798921685fa2dfe7c480d31d122df586de52a675f46d1c2d25ed5"
  license "MIT"

  bottle do
    manifest_sha256 "fbd7b5ebc5d2c61ba568edef5a77923c1b8d05b5ca479c3dd41e11b548e745d5"
    sha256 arm64_golden_gate: "58d1127140fd7eacdecd8062aa8a453559e82c2c553ef1022bc295ee76c43a16"
    sha256 arm64_tahoe:       "5a2e414a1ebe34f70996d78ada8175ec0ecd0defd46caa939a38279e1753fa1d"
    sha256 arm64_sequoia:     "1d3428e76412b433d109cf2ca170de2b08ca53c331ae79d755cb5654fe946496"
    sha256 arm64_linux:       "13aee8bc5f42b5c5b40a0fe7b11332d808f51eb43b61a4732d4cc333e56731a9"
    sha256 x86_64_linux:      "dcf86c7eb50d1deca8867871cacb73d8a35c7c44ffbd7b5f7eb9947f268e7f0f"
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
