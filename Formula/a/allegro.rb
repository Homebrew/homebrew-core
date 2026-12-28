class Allegro < Formula
  desc "C/C++ multimedia library for cross-platform game development"
  homepage "https://liballeg.org/"
  license "Zlib"
  compatibility_version 1
  head "https://github.com/liballeg/allegro5.git", branch: "master"

  stable do
    url "https://github.com/liballeg/allegro5/releases/download/5.2.11.3/allegro-5.2.11.3.tar.gz"
    sha256 "aba4679a5b1f2bf62482eba6e8814a94de7ffc86de5f8587ba199fcc61b4a04f"

    # Avoid GLU dependency on Linux
    patch do
      url "https://github.com/liballeg/allegro5/commit/fc2fbfa1cb2312b28c8be9616742a8e4c0076cc1.patch?full_index=1"
      sha256 "a92eeb7f10c58b72b7ebc8a9fea16c41a7ba778da40918cef6b0ebc43d45d8f9"
      type :backport
      resolves "https://github.com/liballeg/allegro5/pull/1779"
    end

    # Remove unwanted buildpath to fix CMake configuration file
    patch do
      url "https://github.com/liballeg/allegro5/commit/97fd5fcc920587aa7ae40ea75987d7a4187c9442.patch?full_index=1"
      sha256 "6577c00d1c5157b74a46553381a429320a1541c1e3407f5a337fc0e61e302abb"
      type :backport
      resolves "https://github.com/liballeg/allegro5/pull/1695"
    end
  end

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "938f402caba7b7052074076f793357372034c4a592d6362d4fe86e276f7c2c37"
    sha256 cellar: :any, arm64_golden_gate: "4c76e2e8842a6e99a5b884a734d9d5d4ebf8d66aadab4d75c8a862c561b48302"
    sha256 cellar: :any, arm64_tahoe:       "c316cf5504d6355dd198d82c8707b63b2a5968237443d8615f7f5873aff7d48c"
    sha256 cellar: :any, arm64_sequoia:     "6c8d43362884e865f3d7f7d3c770e66721398069c6b49113f3ee74830a50094e"
    sha256 cellar: :any, arm64_linux:       "fbcf82741d65cdf9ef9e40dc3f910f266877e4ef0d46eb949091612a3f30f018"
    sha256 cellar: :any, x86_64_linux:      "023ca0485c27b11e3386dbc1eec1dd57072cee0574fb9d1e3bff624e2dc0dfd3"
  end

  depends_on "cmake" => :build
  depends_on "flac"
  depends_on "freetype"
  depends_on "jpeg-turbo"
  depends_on "libogg"
  depends_on "libopenmpt"
  depends_on "libpng"
  depends_on "libvorbis"
  depends_on "opusfile"
  depends_on "physfs"
  depends_on "theora"
  depends_on "webp"

  on_macos do
    depends_on "opus"
  end

  on_linux do
    depends_on "libglvnd"
    depends_on "libx11"
    depends_on "libxcursor"
    depends_on "libxi"
    depends_on "libxinerama"
    depends_on "libxrandr"
    depends_on "libxscrnsaver"
  end

  deny_network_access!

  def install
    cmake_args = %W[
      -DWANT_DEMO=OFF
      -DWANT_DOCS=OFF
      -DWANT_DUMB=OFF
      -DWANT_EXAMPLES=OFF
      -DWANT_TESTS=OFF
      -DCMAKE_INSTALL_RPATH=#{rpath}
    ]

    system "cmake", "-S", ".", "-B", "build", *cmake_args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"allegro_test.cpp").write <<~CPP
      #include <assert.h>
      #include <allegro5/allegro5.h>

      int main(int n, char** c) {
        if (!al_init()) {
          return 1;
        }
        return 0;
      }
    CPP

    # `allegro_main` runs the program from an NSApplication that never finishes launching without a window server
    system ENV.cxx, "allegro_test.cpp", "-DALLEGRO_NO_MAGIC_MAIN", "-I#{include}", "-L#{lib}",
                    "-lallegro", "-o", "allegro_test"
    system "./allegro_test"
  end
end
