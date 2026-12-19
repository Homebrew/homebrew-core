class Croaring < Formula
  desc "Roaring bitmaps in C (and C++)"
  homepage "https://roaringbitmap.org"
  url "https://github.com/RoaringBitmap/CRoaring/archive/refs/tags/v5.7.0.tar.gz"
  sha256 "4455747de76d3cba27b92967708f667f10243e9b5a756d75d8d4b08c37a511ff"
  license "Apache-2.0"
  compatibility_version 5
  head "https://github.com/RoaringBitmap/CRoaring.git", branch: "master"

  bottle do
    manifest_sha256 "cc49d6c4c517b4b46a680df610f21d029944ce96b5720a05200b18e217776a6e"
    sha256 cellar: :any, arm64_golden_gate: "5ff0ab430173f5fc995186f9a4cecc483b976d1e3bd8e55af6580d58d9dba891"
    sha256 cellar: :any, arm64_tahoe:       "dacaf35391f146f1a8fd61eb4d7cebb1f254b0aadd7cea9d9fca5f5286a5c361"
    sha256 cellar: :any, arm64_sequoia:     "f116049b312334c565814b15078d156081c7d812adfab7a5e9cd049ac2cc7415"
    sha256 cellar: :any, arm64_linux:       "6424760518459f002526d8b154116f2e6d439fbf86446022dbf1f44ceddc5419"
    sha256 cellar: :any, x86_64_linux:      "f9e614270c109045010cdf57e6c99eb6694c162a5665eee78abeec5e9152971e"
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
