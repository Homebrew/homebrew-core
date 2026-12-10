class Libgr < Formula
  desc "GR framework: a graphics library for visualisation applications"
  homepage "https://gr-framework.org/"
  url "https://github.com/sciapp/gr/archive/refs/tags/v0.73.28.tar.gz"
  sha256 "cab04a57869e41a47211f3b282957df730356ec298be00b4b883d9624e589e10"
  license "MIT"

  bottle do
    manifest_sha256 "a3106d612e6b4ea4e3b85b4b64c018cad17591269ce58dc15db1baf16e37a1b7"
    sha256 arm64_golden_gate: "4566503113c51cddb218f7f582807eb679483756997790b46c7e1ed08651b0ca"
    sha256 arm64_tahoe:       "13fdcd796956b41609e70759f89d0ad1cc4b06a36ce1cbae08ea3ef79229b0ab"
    sha256 arm64_sequoia:     "3c86f3aadac044798d484325bbcb7fdcd5fb4f164885fde49544d87f4f1efab0"
    sha256 arm64_linux:       "cf5b30ee7506b7af5c36de25bb077f25baf53531d94975f62d172a597627a58c"
    sha256 x86_64_linux:      "749cdb654fd9a9ca5527ad3cb29615b74fe3c48881cbc153f2fd2d2bfbcdafe0"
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
