class Croaring < Formula
  desc "Roaring bitmaps in C (and C++)"
  homepage "https://roaringbitmap.org"
  url "https://github.com/RoaringBitmap/CRoaring/archive/refs/tags/v5.8.1.tar.gz"
  sha256 "5e7f43cee0ae5f097faed408b80158b0007b8854424f51207046bca95c572cec"
  license "Apache-2.0"
  compatibility_version 6
  head "https://github.com/RoaringBitmap/CRoaring.git", branch: "master"

  bottle do
    manifest_sha256 "12fb250b5c8c9f6fff3a4e4dec62956172e2390e098e8725847fb34cf5feb687"
    sha256 cellar: :any, arm64_golden_gate: "e5bb86e6cf9ad0ad23daff3e2f131cb34f7353f826e7c2e47df54c37a1a3b90b"
    sha256 cellar: :any, arm64_tahoe:       "452b335b978c0027c4f1ffcd13ac676a1b232369b1c769d52590b326ebb1ceb6"
    sha256 cellar: :any, arm64_sequoia:     "8b978c48a1edb19e39f55c207d36622ca92b1b9041d94e52498a8badce6359fd"
    sha256 cellar: :any, arm64_linux:       "1a9058f9c56e26855e17d76c0f68c5ca70f4fb5a10a0a28c20615e8afdfa7804"
    sha256 cellar: :any, x86_64_linux:      "0eb68bc5e648c514f9472792e7484501c894da1f8b80c02b9bb1a11b5cb69db9"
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
