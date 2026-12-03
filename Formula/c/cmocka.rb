class Cmocka < Formula
  desc "Unit testing framework for C"
  homepage "https://cmocka.org/"
  url "https://cmocka.org/files/2.0/cmocka-2.0.4.tar.xz"
  sha256 "3791c0dbdb3f685a6f199c1f80b75a02b3eb5f43c807163eb7e684f2342a6565"
  license "Apache-2.0"
  compatibility_version 1
  head "https://git.cryptomilk.org/projects/cmocka.git", branch: "master"

  bottle do
    manifest_sha256 "95feabcd66c0fa9cb7343dc565954e7b2f33ddd51903cb32c0d7758e1931f79a"
    sha256 cellar: :any, arm64_golden_gate: "bd26eda2485d0611d376d705b9d0e3f13098b5699be5a3278df3f0c871dbb4f7"
    sha256 cellar: :any, arm64_tahoe:       "21b5ebbe72c3f9fc0790b6887bcb3724b38cc777d9466411112ba358cf71897c"
    sha256 cellar: :any, arm64_sequoia:     "43568ffb0d4c391a17310ee6b0178103d7a4876be6ce96945cc2b22a15ef6a74"
    sha256 cellar: :any, arm64_linux:       "6d820aac7adccc7cfbcdd695901fd9b5792a77b6adde9f5871e76cfa0d284859"
    sha256 cellar: :any, x86_64_linux:      "477e52b565dc2b6ce2e786d83360cd709284600b486610d4985197d8bec9729c"
  end

  depends_on "cmake" => :build

  deny_network_access!
  def install
    args = %w[
      -DWITH_STATIC_LIB=ON
      -DWITH_CMOCKERY_SUPPORT=ON
      -DUNIT_TESTING=ON
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <stdarg.h>
      #include <stddef.h>
      #include <setjmp.h>
      #include <cmocka.h>

      static void null_test_success(void **state) {
        (void) state; /* unused */
      }

      int main(void) {
        const struct CMUnitTest tests[] = {
            cmocka_unit_test(null_test_success),
        };
        return cmocka_run_group_tests(tests, NULL, NULL);
      }
    C
    system ENV.cc, "test.c", "-I#{include}", "-L#{lib}", "-lcmocka", "-o", "test"
    system "./test"
  end
end
