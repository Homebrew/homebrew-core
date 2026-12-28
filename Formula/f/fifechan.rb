class Fifechan < Formula
  desc "C++ GUI library designed for games"
  homepage "https://fifengine.github.io/fifechan/"
  url "https://github.com/fifengine/fifechan/archive/refs/tags/v0.3.0.tar.gz"
  sha256 "8295ba2f2988f13f7c574cbc53eb1d30bc35ea78c79e53c2728ca23e30635425"
  license "LGPL-2.1-or-later"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "d5bf23df9e1541d51d244b07a60bfa6e2bc537eda53cf32d76dade6966fe338b"
    sha256 cellar: :any, arm64_golden_gate: "98866662644a39a893ae128cb3e79a5129a1511a0c4d7c250d95bfac778446cb"
    sha256 cellar: :any, arm64_tahoe:       "6bd7a59d66022e346ae6b724b8f8401c2ff8869f1c736689bea423c40b15aced"
    sha256 cellar: :any, arm64_sequoia:     "7b0787d08d15037616c56a41cf8ae2484ed9606e8b2d1153797507acf29dafc4"
    sha256 cellar: :any, arm64_linux:       "4bd28c38da033f13797ed0b1828c28701c9c7cbc281380cc1184bb92f58d1652"
    sha256 cellar: :any, x86_64_linux:      "a78336574af0fc2d221c3c253f76556b7237ae9a6159a09a7f08cc0275d38d5d"
  end

  depends_on "cmake" => :build
  depends_on "utf8cpp" => :build
  depends_on "freetype"
  depends_on "sdl3"
  depends_on "sdl3_image"
  depends_on "sdl3_ttf"

  on_linux do
    depends_on "libglvnd"
  end

  deny_network_access!

  def install
    args = %W[
      -DUSE_VCPKG=OFF
      -DFIFEGUI_EXAMPLES=OFF
      -DFIFEGUI_TESTS=OFF
      -DCMAKE_INSTALL_RPATH=#{rpath}
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"fifechan_test.cpp").write <<~CPP
      #include <fifechan.hpp>
      int main(int n, char** c) {
        fcn::Container* mContainer = new fcn::Container();
        if (mContainer == nullptr) {
          return 1;
        }
        return 0;
      }
    CPP

    system ENV.cxx, "fifechan_test.cpp", "-std=c++20", "-I#{include}", "-L#{lib}", "-lfifechan", "-o", "fifechan_test"
    system "./fifechan_test"
  end
end
