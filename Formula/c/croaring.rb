class Croaring < Formula
  desc "Roaring bitmaps in C (and C++)"
  homepage "https://roaringbitmap.org"
  url "https://github.com/RoaringBitmap/CRoaring/archive/refs/tags/v5.6.1.tar.gz"
  sha256 "222e7d3a06aa1ef548b5ca54f2294bf839edb1fdf02eeabaddbfe0356ee07572"
  license "Apache-2.0"
  compatibility_version 4
  head "https://github.com/RoaringBitmap/CRoaring.git", branch: "master"

  bottle do
    manifest_sha256 "1294020ec0833a95add95f22fc6697db3c150a6a39be2601c6e6a9a59118c8c9"
    sha256 cellar: :any, arm64_golden_gate: "bb62925e1801d4da720f2e9d34715f276037b982b6bd8c60fe2b8e8fea1f5c83"
    sha256 cellar: :any, arm64_tahoe:       "3f33d337666cf69d1c07906f026a23dbd2c9c3265da6e25a6eb48d4eeadd2e5e"
    sha256 cellar: :any, arm64_sequoia:     "4626197151d7401a58f210cd48abdbb52fe6a962f87806f5d9552f440db45871"
    sha256 cellar: :any, arm64_linux:       "089c68b7e1da9806635d2f385c7b3708ea07410b161361b1dfd0e5920d6d3230"
    sha256 cellar: :any, x86_64_linux:      "15da23dc48bb9952290b55da33e2c2c324ebdfb3e240c08874d40cdaf72ad999"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build",
                    "-DBUILD_SHARED_LIBS=ON",
                    "-DENABLE_ROARING_TESTS=OFF",
                    "-DROARING_BUILD_LTO=ON",
                    "-DROARING_BUILD_STATIC=OFF",
                    "-DROARING_USE_CPM=OFF",
                    *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <stdio.h>
      #include <roaring/roaring.h>
      int main() {
          roaring_bitmap_t *r1 = roaring_bitmap_create();
          for (uint32_t i = 100; i < 1000; i++) roaring_bitmap_add(r1, i);
          printf("cardinality = %d\\n", (int) roaring_bitmap_get_cardinality(r1));
          roaring_bitmap_free(r1);
          return 0;
      }
    C
    system ENV.cc, "test.c", "-I#{include}", "-L#{lib}", "-lroaring", "-o", "test"
    assert_equal "cardinality = 900\n", shell_output("./test")
  end
end
