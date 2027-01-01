class Edencommon < Formula
  desc "Shared library for Watchman and Eden projects"
  homepage "https://github.com/facebookexperimental/edencommon"
  url "https://github.com/facebookexperimental/edencommon/archive/refs/tags/v2026.12.14.00.tar.gz"
  sha256 "e33ab577d896a0b95823bfe3c3e399b0e1dcbb56690adba7605632ca473bf0eb"
  license "MIT"
  revision 1
  compatibility_version 1
  head "https://github.com/facebookexperimental/edencommon.git", branch: "main"

  bottle do
    manifest_sha256 "22356a6df65adb95c153ae7e70fa5d4866c65fc214ce3ebb1fd0ff9a26d40569"
    sha256 cellar: :any, arm64_golden_gate: "d7c83445b386e832a470bd9562fafa56f36637ce083a2f7189730c9d16735fa8"
    sha256 cellar: :any, arm64_tahoe:       "6dddf1148267014a70d9bfa278ca0999691010d302749fb0340a5084a6c54623"
    sha256 cellar: :any, arm64_sequoia:     "97e82d16245663c147a9b4d186e32bee829a839deebf460bc58cb4c3cf70213b"
    sha256 cellar: :any, arm64_linux:       "b56a1bf96770acc4dee14dd66f6d586554b2cb38fe6cad21b58aa3da6dbcb333"
    sha256 cellar: :any, x86_64_linux:      "e88d06626b245d9c77aaac8a6bcf7ce7385fafd7996186387fec0c48763ef2b4"
  end

  depends_on "cmake" => :build
  depends_on "fbthrift" => :build
  depends_on "gflags" => :build
  depends_on "glog" => :build
  depends_on "googletest" => :build
  depends_on "mvfst" => :build
  depends_on "wangle" => :build
  depends_on "boost"
  depends_on "fb303"
  depends_on "fmt"
  depends_on "folly"

  deny_network_access!

  def install
    # Fix "Process terminated due to timeout" by allowing a longer timeout.
    # Related: https://gitlab.kitware.com/cmake/cmake/-/issues/26773
    test_cmakelists = %w[
      eden/common/os/test/CMakeLists.txt
      eden/common/utils/test/CMakeLists.txt
    ]
    inreplace test_cmakelists, /(gtest_discover_tests\(.*)\)/, "\\1 DISCOVERY_TIMEOUT 60)"

    # Avoid having to build FBThrift py library
    inreplace "CMakeLists.txt", "COMPONENTS cpp2 py)", "COMPONENTS cpp2)"

    shared_args = %W[
      -DCMAKE_CXX_STANDARD=20
      -DCMAKE_DISABLE_FIND_PACKAGE_LibUnwind=ON
      -DBUILD_SHARED_LIBS=ON
      -DCMAKE_INSTALL_RPATH=#{rpath}
    ]
    shared_args << "-DCMAKE_SHARED_LINKER_FLAGS=-Wl,-undefined,dynamic_lookup -Wl,-dead_strip_dylibs" if OS.mac?

    system "cmake", "-S", ".", "-B", "_build", *shared_args, *std_cmake_args
    system "cmake", "--build", "_build"
    system "cmake", "--install", "_build"
  end

  test do
    (testpath/"test.cc").write <<~CPP
      #include <eden/common/utils/ProcessInfo.h>
      #include <cstdlib>
      #include <iostream>

      using namespace facebook::eden;

      int main(int argc, char **argv) {
        if (argc <= 1) return 1;
        int pid = std::atoi(argv[1]);
        std::cout << readProcessName(pid) << std::endl;
        return 0;
      }
    CPP

    system ENV.cxx, "-std=c++20", "-I#{include}", "test.cc",
                    "-L#{lib}", "-L#{formula_opt_lib("folly")}",
                    "-L#{formula_opt_lib("boost")}", "-L#{formula_opt_lib("glog")}", "-L#{formula_opt_lib("fmt")}",
                    "-ledencommon_utils", "-lfolly", "-lfmt", "-lboost_context", "-lglog", "-o", "test"
    assert_match "ruby", shell_output("./test #{Process.pid}")
  end
end
