class Fb303 < Formula
  desc "Thrift functions for querying information from a service"
  homepage "https://github.com/meta/fb303"
  url "https://github.com/meta/fb303/archive/refs/tags/v2026.12.14.00.tar.gz"
  sha256 "ff28bd98b8c7fcf7b7074a569418157eedde7bcbb3acb035dc423a585b8a528f"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/meta/fb303.git", branch: "main"

  bottle do
    manifest_sha256 "ba6142bc7085d9fe26411894a12761596d2b422b5ca36aa45f82bbae5cadc7e6"
    sha256 cellar: :any, arm64_golden_gate: "4a118f2b25e0152be4a98db42c428888b8b23e721845909f689e47074508e507"
    sha256 cellar: :any, arm64_tahoe:       "8d9de07e6126dd614b12f701eb5c3e8ac4ed3831363761fedd1dbcca8b490347"
    sha256 cellar: :any, arm64_sequoia:     "4c1a845fd058507895f9ef64a5c8355cfed35e8bac0596ce2edb83081f0f7c31"
    sha256 cellar: :any, arm64_linux:       "194fc20f96450e7e63225d0f2c8b9e9859144ff8cc4ee7b2e175313e4957057b"
    sha256 cellar: :any, x86_64_linux:      "d4a928a58b6d3c1a55f0029d98f4a5c011d583bc8edc342f390e6c77ce775fee"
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
