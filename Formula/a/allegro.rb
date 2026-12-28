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
    rebuild 2
    manifest_sha256 "1e232a14b792122de6ef238a30860680d4357c259396ccb96305417b0ca8aeaf"
    sha256 cellar: :any, arm64_golden_gate: "5e55a0e94b7c7832b72bdc2e3140d0ee085d72ee8508066f572f992e61a1bed0"
    sha256 cellar: :any, arm64_tahoe:       "01540fc9e79ed6802ad43a80f790b958f4f66cf02770d41650be2630c0ded5f4"
    sha256 cellar: :any, arm64_sequoia:     "0c960b86f718cccbb419f141947faf255cae2e55df5bbfe88567ee2824a4e844"
    sha256 cellar: :any, arm64_linux:       "52159b30a4434daa7664a7f8dc46a8f335a369df79e41384ce756188214621b3"
    sha256 cellar: :any, x86_64_linux:      "b5eb604ef8bba00fbd95102937203fe88043ea18e112c449d87bb87ee1ae30b8"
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
