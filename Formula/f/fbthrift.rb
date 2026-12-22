class Fbthrift < Formula
  desc "Facebook's branch of Apache Thrift, including a new C++ server"
  homepage "https://github.com/meta/fbthrift"
  url "https://github.com/meta/fbthrift/archive/refs/tags/v2026.12.14.00.tar.gz"
  sha256 "41a0a876c46fdea0d2cdd778c49a1bdec233eee322420c0b8963ea3c7f4caa3b"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/meta/fbthrift.git", branch: "main"

  bottle do
    manifest_sha256 "8c66004f160687655968a004147e1863e1276f48c45005e76aae124584d9d3dc"
    sha256 cellar: :any, arm64_golden_gate: "329ce093e93d31ada94b08efe7b74cd2e8ad58dd9187001ac4f2504008adbd16"
    sha256 cellar: :any, arm64_tahoe:       "9c2e5c826b44c8294ec6c6525ffc223e5b6df8471aae7083efc4294cb7fd7703"
    sha256 cellar: :any, arm64_sequoia:     "053c9f232fd2d5577da713fb6051759342a12723f3b9f6b2fcee03f50957a919"
    sha256 cellar: :any, arm64_linux:       "15d9f5222656d158b29fe1c270b4ab635525587f1a1e1cfc97bf916e779fc249"
    sha256 cellar: :any, x86_64_linux:      "1801d924ca2d3fae2c5238194f359af65edca30f464def12d34049aef862dece"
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
