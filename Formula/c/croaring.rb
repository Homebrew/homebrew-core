class Croaring < Formula
  desc "Roaring bitmaps in C (and C++)"
  homepage "https://roaringbitmap.org"
  url "https://github.com/RoaringBitmap/CRoaring/archive/refs/tags/v5.8.4.tar.gz"
  sha256 "d7625fb0702da3518e5a6f31570d17a57ca5fe5d61181268141678fcba9690c9"
  license "Apache-2.0"
  compatibility_version 6
  head "https://github.com/RoaringBitmap/CRoaring.git", branch: "master"

  bottle do
    manifest_sha256 "1e1589941553da88c9d5e17f954eaa7c2fb9915e6d5806efe05d0da11c337781"
    sha256 cellar: :any, arm64_golden_gate: "4294c95bbe0cbcb470d7fb12ff15e2e1520f7ecc4399ed3d366315459f073475"
    sha256 cellar: :any, arm64_tahoe:       "d4063abe3b2e6b2ebefb5665759ee0825646db1671b1ca6eea58e6c277d5eaf0"
    sha256 cellar: :any, arm64_sequoia:     "a26b27c7a3ecfc4db447f8e36facc46511903f6fe0de574f2ba2020a8eb32979"
    sha256 cellar: :any, arm64_linux:       "7eaeb2f60e6ab4b5df44165bac409cd7f63cc005fd897604fcfdec5aa23830ad"
    sha256 cellar: :any, x86_64_linux:      "cfcd63c6ed93caabe5f5cbb655d8fca3564ba99f98c8be6ebabc704f2acd1e7b"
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
