class Cgreen < Formula
  desc "Modern, readable & portable unit testing & mocking for C and C++"
  homepage "https://github.com/cgreen-devs/cgreen"
  url "https://github.com/cgreen-devs/cgreen/archive/refs/tags/1.7.1.tar.gz"
  sha256 "220ea05a6f6a1084f7e3e2ae469c9815f59986a9bc5a88c22c9fc3a5fc0c5343"
  license "ISC"
  head "https://github.com/cgreen-devs/cgreen.git", branch: "master"

  bottle do
    manifest_sha256 "9bd87abf09e7e4aea3058dfbee2022ff2d5814db568da55e4de62b9219d2b4c4"
    sha256 cellar: :any, arm64_golden_gate: "0ea6f0ca2b77a2ffc033959c7512744b40227afa3d5e2d6ad5080d79bcdfb299"
    sha256 cellar: :any, arm64_tahoe:       "a0b75e181a1daad2e3507a9cae9a957d802e5abd9dd3b27bb83f2b2e415f1993"
    sha256 cellar: :any, arm64_sequoia:     "6ffac7b57acf58e95f56cbb48c38b78d538e5d18226ad6f9dc501ad2cfeb7a4b"
    sha256 cellar: :any, arm64_linux:       "d154ae1a2f0821f4a6afa5f5158ce28ad1e07ac839055265247873beb366e25a"
    sha256 cellar: :any, x86_64_linux:      "136e71457cceb8f5b0b8f6bd72447797a54e0c576ac387ccb96a19c13c7ec594"
  end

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
