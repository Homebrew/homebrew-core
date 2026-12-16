class Cgreen < Formula
  desc "Modern, readable & portable unit testing & mocking for C and C++"
  homepage "https://github.com/cgreen-devs/cgreen"
  url "https://github.com/cgreen-devs/cgreen/archive/refs/tags/1.7.1.tar.gz"
  sha256 "220ea05a6f6a1084f7e3e2ae469c9815f59986a9bc5a88c22c9fc3a5fc0c5343"
  license "ISC"
  head "https://github.com/cgreen-devs/cgreen.git", branch: "master"

  depends_on "cmake" => :build

  uses_from_macos "libxml2"

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", "-DCGREEN_WITH_UNIT_TESTS=OFF", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"cgreen_tests.c").write <<~C
      #include <cgreen/cgreen.h>
      #include <cgreen/mocks.h>

      Describe(Cgreen);
      BeforeEach(Cgreen) {}
      AfterEach(Cgreen) {}

      static int mocked_function(char *string) {
          return (int)mock(string);
      }

      Ensure(Cgreen, can_mock_a_simple_function) {
          expect(mocked_function, when(string, is_equal_to_string("Hello, Homebrew!")),
                 will_return(42));
          assert_that(mocked_function("Hello, Homebrew!"), is_equal_to(42));
      }
    C
    system ENV.cc, "-shared", "-fPIC", "cgreen_tests.c", "-o", shared_library("cgreen_tests"),
           "-I#{include}", "-L#{lib}", "-lcgreen"
    assert_match "2 passes", shell_output("#{bin}/cgreen-runner #{shared_library("cgreen_tests")}")
  end
end
