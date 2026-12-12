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
    manifest_sha256 "cd676ceb3435723d2ebd32aeceede6f86f7b5a8e7a85b7a421bc3885f8f46a2b"
    sha256 cellar: :any, arm64_golden_gate: "8696a6ab151b119179051fc3be34b78a95f2f8ee3833547be777fba29f688776"
    sha256 cellar: :any, arm64_tahoe:       "920843eb1b6fd69c1dbe662f1aa419322b4c344097e8c788a25573186a901b3a"
    sha256 cellar: :any, arm64_sequoia:     "4c17561ffc846046ec52f8097a04e2d9e0a1fe670764b68e40de48e8799953ff"
    sha256 cellar: :any, arm64_linux:       "4c8c3b9b2ae38bb248e3ee1918d7273aae07ff4a3f524788401740ac2847994e"
    sha256 cellar: :any, x86_64_linux:      "a0369de1606ea22cd3bb31962ebc0d776d199e637586b2b39f253157e84d0a94"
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
