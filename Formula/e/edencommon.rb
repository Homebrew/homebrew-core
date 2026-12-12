class Edencommon < Formula
  desc "Shared library for Watchman and Eden projects"
  homepage "https://github.com/facebookexperimental/edencommon"
  url "https://github.com/facebookexperimental/edencommon/archive/refs/tags/v2026.12.07.00.tar.gz"
  sha256 "df6296a5fd381e1a7d308195403d298c9416d2d323b06d67116616a28a494075"
  license "MIT"
  revision 1
  compatibility_version 1
  head "https://github.com/facebookexperimental/edencommon.git", branch: "main"

  bottle do
    manifest_sha256 "d10b9e6804c88e0e49ccbf2fdb55cf206e3e6cecaba3ae3ba53c0ea7b0c02cb4"
    sha256 cellar: :any, arm64_golden_gate: "7d089f0f97119ee7f1840ecbbf45d8910eea5d46093a3ee099f60473b38ffe9b"
    sha256 cellar: :any, arm64_tahoe:       "72c83820ff4430cfcd59cbba326af2c06b2bc78ba362a1528138f35d85058981"
    sha256 cellar: :any, arm64_sequoia:     "0ce85dc0bfeed5f9a9dd2f7a9dadb26fdedf4f010ce69e571a00baea53dfe394"
    sha256 cellar: :any, arm64_linux:       "eb8f2babba7d137c663c2fadcd6bf9dae50ad4f851bd9339293eb3850a6018b4"
    sha256 cellar: :any, x86_64_linux:      "79c160a9c70c7675d7bf89fb0b4a1b2721f7f15f879d6842ed1da678800bb022"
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
