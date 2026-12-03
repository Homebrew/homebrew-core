class Croaring < Formula
  desc "Roaring bitmaps in C (and C++)"
  homepage "https://roaringbitmap.org"
  url "https://github.com/RoaringBitmap/CRoaring/archive/refs/tags/v5.6.0.tar.gz"
  sha256 "0f2af05b04d2a77185ed71dd27da0f01665c7b688a61ce0f9f3dc3f758236657"
  license "Apache-2.0"
  compatibility_version 4
  head "https://github.com/RoaringBitmap/CRoaring.git", branch: "master"

  bottle do
    manifest_sha256 "2acf2b32caa89513a2b42672433cb38561ab415be64ed29e91a1359c3ea265b3"
    sha256 cellar: :any, arm64_golden_gate: "01dd2f0a31a3456843e54d5dbc7974af30399f3aa326f4faf3824084bcf1dc6d"
    sha256 cellar: :any, arm64_tahoe:       "4f758f7b405f72d08a6dd073262cb3672f363a35dc60a7a672188378ed620f56"
    sha256 cellar: :any, arm64_sequoia:     "cdf17586d5f8bb233ae93e6e6e19e31334140f5bdade573b9006bd84ea7ff044"
    sha256 cellar: :any, arm64_linux:       "7894b63054ea0a541417661a3477e9d2f7de0ee0f2efe046a91a1029dcfcdd61"
    sha256 cellar: :any, x86_64_linux:      "37660fdad0494cc4ef702a723fd51e82b7368ab59af03418eb39ab6c308ae0a2"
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
