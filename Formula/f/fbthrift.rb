class Fbthrift < Formula
  desc "Facebook's branch of Apache Thrift, including a new C++ server"
  homepage "https://github.com/meta/fbthrift"
  url "https://github.com/meta/fbthrift/archive/refs/tags/v2026.12.07.00.tar.gz"
  sha256 "647afe910ea7f1b85ce93afd51829d9e767e81877ba512d4f792fbf7b763ce66"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/meta/fbthrift.git", branch: "main"

  bottle do
    manifest_sha256 "a2efbb2d4eb3ca839da2f24c35ab84df78ff1f8ab14c86925da5d284243de598"
    sha256 cellar: :any, arm64_golden_gate: "70abc19e01f213a49858b60b7f085a0ea1b216385d87edfde9ed7a9aaebf7a93"
    sha256 cellar: :any, arm64_tahoe:       "ae4fb138106039714af9cb8579237507f54e96aca51bc5b6f4463f1bbe517426"
    sha256 cellar: :any, arm64_sequoia:     "066e2990163f7d04bd67915afcaf5e2cdf84849899a223bc6cf3378807e10181"
    sha256 cellar: :any, arm64_linux:       "9c8a2ee6dc27e1a4a9548961fa4f265cc0975d82306fa6fe0299969531e434d5"
    sha256 cellar: :any, x86_64_linux:      "f5d295d0e1ae19061e1f337baa6bef9f6e3684c6a28d798870daff72ed2714be"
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
