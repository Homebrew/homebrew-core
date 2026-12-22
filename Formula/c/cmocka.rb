class Cmocka < Formula
  desc "Unit testing framework for C"
  homepage "https://cmocka.org/"
  url "https://cmocka.org/files/2.0/cmocka-2.0.5.tar.xz"
  sha256 "84303d93cff31654a52deb500b2593dac188abd4420bafa9cf7ed346670368c1"
  license "Apache-2.0"
  compatibility_version 1
  head "https://git.cryptomilk.org/projects/cmocka.git", branch: "master"

  bottle do
    manifest_sha256 "8c310bb7220eddc2e10a890e34f16caa4c498e8872a8b01a72afd0ec9adb237b"
    sha256 cellar: :any, arm64_golden_gate: "1271e378260e3937aa94f162855c1c87cd0876fc099bd05ecc4c93e1b64d8fa8"
    sha256 cellar: :any, arm64_tahoe:       "89922cf2e79ed2373d4e9855cd63d80578de9daa3181b4f75ae0f8874b166c16"
    sha256 cellar: :any, arm64_sequoia:     "40a34cff175d6bff5500d82a0fdde8acc71ea7d655c87e2b5fcca85ed7bc6512"
    sha256 cellar: :any, arm64_linux:       "39f9f10b875538939ce3f17498093add432a9de17589924bdbaf760710356c79"
    sha256 cellar: :any, x86_64_linux:      "ccd0446ba9c3b9d3bb85b5752af872abc61d546f8ce0f72adeb70791aa05cb11"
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
