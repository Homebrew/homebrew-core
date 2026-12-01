class Cmocka < Formula
  desc "Unit testing framework for C"
  homepage "https://cmocka.org/"
  url "https://cmocka.org/files/2.0/cmocka-2.0.3.tar.xz"
  sha256 "8523d5b48d86d1e92985bc8ce3687196865a6e3fe38be92dc8c96bde9c4e421a"
  license "Apache-2.0"
  compatibility_version 1
  head "https://git.cryptomilk.org/projects/cmocka.git", branch: "master"

  bottle do
    manifest_sha256 "7c0dbee3b8bbecfcca13af375cc1e70084b55dfd498eaa68eea37af4f403a415"
    sha256 cellar: :any, arm64_golden_gate: "848631447a65a82155e2e102167226d469d102448e1ae27556836bc969ff00f1"
    sha256 cellar: :any, arm64_tahoe:       "73f7f3b320a5e9a995bad24e73fbc307121ccc646f5680f524532608b384e66c"
    sha256 cellar: :any, arm64_sequoia:     "53bbd6ced4f24f808ea528b032bf7927b9d1df902e2bffc2ba5a02eff1fbb709"
    sha256 cellar: :any, arm64_linux:       "e1168a19c4435b05747ce7e18563bd139bb6232bcc52004da5d8f26a26efd74e"
    sha256 cellar: :any, x86_64_linux:      "1209ef73ad66222c50bdc8a749168ddd0d40503e148d23a0fe42a309b2a16686"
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
