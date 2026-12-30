class Croaring < Formula
  desc "Roaring bitmaps in C (and C++)"
  homepage "https://roaringbitmap.org"
  url "https://github.com/RoaringBitmap/CRoaring/archive/refs/tags/v5.8.3.tar.gz"
  sha256 "5b1b18f7612cd7ee51b4c0e61f834b2135020fb5b23e8854e4a983411166554b"
  license "Apache-2.0"
  compatibility_version 6
  head "https://github.com/RoaringBitmap/CRoaring.git", branch: "master"

  bottle do
    manifest_sha256 "0362b499c4a3a37bbea2773b1f62260b750af7ada35ad9b14a58924a551ec823"
    sha256 cellar: :any, arm64_golden_gate: "9f6a5e711c2daa6b330d1ddf1ae665c0a1b70d6209fbd05534b5be677280e642"
    sha256 cellar: :any, arm64_tahoe:       "90fc78e8fb9e4663d41409f09a2949fcd15f8427bda4c9ece23705e4619ccd45"
    sha256 cellar: :any, arm64_sequoia:     "d24d70ab678b8d4b8cf5b0fa5c86791b09ee8e75d13f71890bf81044b10c698b"
    sha256 cellar: :any, arm64_linux:       "ba885cceb24e3e0cfcd0a83dd71339ad5756e2e5ba51541a95e1da0aa159dced"
    sha256 cellar: :any, x86_64_linux:      "45233ce6c183a54206c0dc9ef765bbf263e8e3a9510d6c1636c8027ef8ce1da6"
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
