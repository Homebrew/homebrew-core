class Croaring < Formula
  desc "Roaring bitmaps in C (and C++)"
  homepage "https://roaringbitmap.org"
  url "https://github.com/RoaringBitmap/CRoaring/archive/refs/tags/v5.7.1.tar.gz"
  sha256 "3444171b1e924703074c86b2ff7de7f49ef9b860aca1b87b849d80bcf19d9468"
  license "Apache-2.0"
  compatibility_version 5
  head "https://github.com/RoaringBitmap/CRoaring.git", branch: "master"

  bottle do
    manifest_sha256 "79d557374f2ffabb520ad0bdef81ca8244de7396b1808a84a75b02fbbad03336"
    sha256 cellar: :any, arm64_golden_gate: "2f44ff324648805de5bd4add0c778af06bf3f0afafc0cb3acb65e31f219a5710"
    sha256 cellar: :any, arm64_tahoe:       "2da8e039b699326aa98bf2e3a573b99a493a1f9641e8966853e4e81024c22ac4"
    sha256 cellar: :any, arm64_sequoia:     "75c6fa2abc899019f48f0429c95c7d5854b81fdca1c6ec8ad8d2f0dd41987ca0"
    sha256 cellar: :any, arm64_linux:       "7750b302ebaa1a524addbb9f56cfccf26f10a018003e8447b13e3a442467aa4d"
    sha256 cellar: :any, x86_64_linux:      "77a804dea5b79d2087f8f1dcc67f9009e60a2c208260fff362c871beb2a0a66e"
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
