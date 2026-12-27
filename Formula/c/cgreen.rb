class Cgreen < Formula
  desc "Modern, readable & portable unit testing & mocking for C and C++"
  homepage "https://github.com/cgreen-devs/cgreen"
  url "https://github.com/cgreen-devs/cgreen/archive/refs/tags/1.7.2.tar.gz"
  sha256 "7b4eb2fecc2fa891c0f329e5765891ce0027e0c0beaf50ceb7d481aa35298460"
  license "ISC"
  head "https://github.com/cgreen-devs/cgreen.git", branch: "master"

  bottle do
    manifest_sha256 "9d248ea2e5a812738b184a5a32f587c4c36a0bebade83b4776d681e6c6041628"
    sha256 cellar: :any, arm64_golden_gate: "cba9829ced9845b46c308b60da4b0af8c118477b7c749572c4db6e6b0bc7764a"
    sha256 cellar: :any, arm64_tahoe:       "4868ee9eda6a51315699fe1a0341c02809da0034d03dd4e66448d337d303a46b"
    sha256 cellar: :any, arm64_sequoia:     "056ccb171266cfb0b64475b3089b55116fdf0513652130b74a0d7ebdadfebf71"
    sha256 cellar: :any, arm64_linux:       "124444caf83690bd070c86715c67578f5cc8b95a9197a2922431051bfc6526ca"
    sha256 cellar: :any, x86_64_linux:      "15a8a685f2fbdd7eb005c5972c0deeba4e95224f94ef663d9d7e95dd24a71d85"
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
