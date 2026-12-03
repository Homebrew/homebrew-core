class Fbthrift < Formula
  desc "Facebook's branch of Apache Thrift, including a new C++ server"
  homepage "https://github.com/meta/fbthrift"
  url "https://github.com/meta/fbthrift/archive/refs/tags/v2026.11.30.00.tar.gz"
  sha256 "62c4c275bcc7b1794c4bb1b8b6e4d0a8a227ce603b9b454cfaba94acb80ef7ce"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/meta/fbthrift.git", branch: "main"

  bottle do
    manifest_sha256 "bae8534fa52545187fef872000d84024381505889c8a6f294bc166a80af51ab3"
    sha256 cellar: :any, arm64_golden_gate: "5a5f851271db1d871f836e51c535cf7ffa47c4c4532fee12f67cbd7c3ac1ce6a"
    sha256 cellar: :any, arm64_tahoe:       "0064bacef8ea71e245634fa937af4a710ff87e7b333071211af779abd85e112e"
    sha256 cellar: :any, arm64_sequoia:     "8ba8d7a3f597f250acfd606418d636a0b46a9af8e6596b9f69fbbbd1c2a030cb"
    sha256 cellar: :any, arm64_linux:       "272c2e306a827d2094169e9579ee3a4a6fcfb579dff128d34f9f9fa0680966f7"
    sha256 cellar: :any, x86_64_linux:      "e3d926013263e91372c168aca99a3c226f51d17a0bac16c9c64339cbe738f6bc"
  end

  depends_on "boost" => :build
  depends_on "cmake" => [:build, :test]
  depends_on "mvfst" => [:build, :test]
  depends_on "zstd" => :build
  depends_on "fizz"
  depends_on "fmt"
  depends_on "folly"
  depends_on "gflags"
  depends_on "glog"
  depends_on "openssl@4"
  depends_on "wangle"
  depends_on "xxhash"

  uses_from_macos "python" => :build

  on_linux do
    depends_on "zlib-ng-compat"
  end

  conflicts_with "thrift", because: "both install `thrift` binaries"

  deny_network_access!

  def install
    ENV["OPENSSL_ROOT_DIR"] = dep("openssl").opt_prefix

    # The static libraries are a bit annoying to build. If modifying this formula
    # to include them, make sure `bin/thrift1` links with the dynamic libraries
    # instead of the static ones (e.g. `libcompiler_base`, `libcompiler_lib`, etc.)
    shared_args = ["-DBUILD_SHARED_LIBS=ON", "-DCMAKE_INSTALL_RPATH=#{rpath}", "-DCMAKE_POSITION_INDEPENDENT_CODE=ON"]
    if OS.mac?
      shared_args << "-DCMAKE_SHARED_LINKER_FLAGS=-Wl,-undefined,dynamic_lookup -Wl,-dead_strip_dylibs"
      shared_args << "-DCMAKE_EXE_LINKER_FLAGS=-Wl,-dead_strip_dylibs"
    end

    system "cmake", "-S", ".", "-B", "build", *shared_args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    elisp.install "thrift/contrib/thrift.el"
    (share/"vim/vimfiles/syntax").install "thrift/contrib/thrift.vim"

    # Save a copy of FindxxHash.cmake to test with as it is used in FBThriftConfig.cmake
    (libexec/"cmake").install "tool/fbcode_builder/CMake/FindXxhash.cmake"
  end

  test do
    (testpath/"example.thrift").write <<~THRIFT
      namespace cpp tamvm

      service ExampleService {
        i32 get_number(1:i32 number);
      }
    THRIFT

    system bin/"thrift1", "--gen", "mstch_cpp2", "example.thrift"
    assert_path_exists testpath/"gen-cpp2"
    assert_predicate testpath/"gen-cpp2", :directory?

    # TODO: consider adding an actual test
    (testpath/"test.cpp").write "int main() { return 0; }\n"

    # Test CMake package to make sure required dependencies without linkage are kept,
    # Link to `FBThrift::transport` as it uses path to `zstd` shared library
    (testpath/"CMakeLists.txt").write <<~CMAKE
      cmake_minimum_required(VERSION 4.0)
      project(test LANGUAGES CXX)

      list(APPEND CMAKE_MODULE_PATH "#{formula_opt_libexec("fizz")}/cmake")
      list(APPEND CMAKE_MODULE_PATH "#{opt_libexec}/cmake")
      find_package(gflags REQUIRED)
      find_package(FBThrift CONFIG REQUIRED)

      add_executable(test test.cpp)
      target_link_libraries(test FBThrift::transport)
    CMAKE

    ENV.append_path "CMAKE_PREFIX_PATH", dep("openssl").opt_prefix
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
  end
end
