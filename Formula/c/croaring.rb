class Croaring < Formula
  desc "Roaring bitmaps in C (and C++)"
  homepage "https://roaringbitmap.org"
  url "https://github.com/RoaringBitmap/CRoaring/archive/refs/tags/v5.8.2.tar.gz"
  sha256 "b49342d1d16f439bd2309a9b18263bacbb812db74c587a80378971d74aaa3330"
  license "Apache-2.0"
  compatibility_version 6
  head "https://github.com/RoaringBitmap/CRoaring.git", branch: "master"

  bottle do
    manifest_sha256 "824a109a4a4c97d610ddca46d9e77cf96c928829189ada4dad55d22fe37e7790"
    sha256 cellar: :any, arm64_golden_gate: "27ebb5009c11206f16397898b9b5a8595c4f55ae828e56723c29d8ad426f8adf"
    sha256 cellar: :any, arm64_tahoe:       "4d3a8f3b11bed5ccfd0861089b58715b1f78e7ce7a56fb5c592d417b2442e00c"
    sha256 cellar: :any, arm64_sequoia:     "e73dc7fe68e38a38160436a8a4aa2d18bfe87edaa3eb178a7b8564cc10ec6573"
    sha256 cellar: :any, arm64_linux:       "d5813fe6a0a0f3350f23ecddf3c07c140147b1553bb104f7d7d35bdfc90c2959"
    sha256 cellar: :any, x86_64_linux:      "4ad181ca9d999e3cd72a02af2b7e1aa47f44079c74c7878c3b3126f6eb062ab8"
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
