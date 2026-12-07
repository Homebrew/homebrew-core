class Fb303 < Formula
  desc "Thrift functions for querying information from a service"
  homepage "https://github.com/meta/fb303"
  url "https://github.com/meta/fb303/archive/refs/tags/v2026.12.07.00.tar.gz"
  sha256 "20760f2b314ffba3badda72045b826009a5cf5ebf2273da89e66d2c3aa4caa42"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/meta/fb303.git", branch: "main"

  bottle do
    manifest_sha256 "217074600df74be4aa38a7e4bdca56fd0ac06925a5825816ba4eda9471edb821"
    sha256 cellar: :any, arm64_golden_gate: "a336071e46bbd7ecbcdf149a31877e52ef6ade759dc1a7930bac1e76ef94e3d8"
    sha256 cellar: :any, arm64_tahoe:       "1e5d30d76f9e86da35ceac308d2c2f3c362c31de8c0ed634bf5bbb598fa78330"
    sha256 cellar: :any, arm64_sequoia:     "e1f4fcc85e3d23b05156593ff303c5f68ac1d17f0652d151053beed18cef5a21"
    sha256 cellar: :any, arm64_linux:       "78c046b84f706df732337d446efc2120e84ad555240f1af29b8615f151c092b2"
    sha256 cellar: :any, x86_64_linux:      "68c9bcacc01d933598caa23969d6b0cbf397f7f49ca95a4ed60821dad9c7d086"
  end

  depends_on "cmake" => [:build, :test]
  depends_on "fizz" => [:build, :test]
  depends_on "mvfst" => [:build, :test]
  depends_on "fbthrift"
  depends_on "fmt"
  depends_on "folly"
  depends_on "gflags"
  depends_on "glog"

  deny_network_access!

  def install
    shared_args = ["-DBUILD_SHARED_LIBS=ON", "-DCMAKE_INSTALL_RPATH=#{rpath}"]
    shared_args << "-DCMAKE_SHARED_LINKER_FLAGS=-Wl,-dead_strip_dylibs" if OS.mac?

    system "cmake", "-S", ".", "-B", "build", "-DPYTHON_EXTENSIONS=OFF", *shared_args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include "fb303/thrift/gen-cpp2/BaseService.h"
      #include <iostream>
      int main() {
        auto service = facebook::fb303::cpp2::BaseServiceSvIf();
        std::cout << service.getGeneratedName() << std::endl;
        return 0;
      }
    CPP

    (testpath/"CMakeLists.txt").write <<~CMAKE
      cmake_minimum_required(VERSION 4.0)
      project(test LANGUAGES CXX)
      set(CMAKE_CXX_STANDARD 20)

      list(APPEND CMAKE_MODULE_PATH "#{formula_opt_libexec("fizz")}/cmake")
      list(APPEND CMAKE_MODULE_PATH "#{formula_opt_libexec("fbthrift")}/cmake")
      find_package(FBThrift CONFIG REQUIRED)
      find_package(wangle CONFIG REQUIRED)
      find_package(fb303 CONFIG REQUIRED)

      add_executable(test test.cpp)
      target_link_libraries(test fb303::fb303_thrift_cpp)
    CMAKE

    ENV.delete "CPATH" if OS.mac?
    folly = Formula["folly"]
    if Tab.for_formula(folly).built_as_bottle
      ENV.remove_from_cflags "-march=native"
      ENV.append_to_cflags "-march=#{Hardware.oldest_cpu}" if Hardware::CPU.intel?
    end

    ENV.append_path "CMAKE_PREFIX_PATH", folly.dep("openssl").opt_prefix

    args = OS.mac? ? [] : ["-DCMAKE_BUILD_RPATH=#{lib};#{HOMEBREW_PREFIX}/lib"]
    system "cmake", "-S", ".", "-B", ".", *args, *std_cmake_args
    system "cmake", "--build", "."
    assert_equal "BaseService", shell_output("./test").strip
  end
end
