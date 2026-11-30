class Fb303 < Formula
  desc "Thrift functions for querying information from a service"
  homepage "https://github.com/meta/fb303"
  url "https://github.com/meta/fb303/archive/refs/tags/v2026.11.30.00.tar.gz"
  sha256 "05b0e206c6774c9c90962a9c8e8e4d4e820a0025fccd8bbca3d6dce0e53b186f"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/meta/fb303.git", branch: "main"

  bottle do
    manifest_sha256 "fefed037a68ad374f942bbcd5b0f8b4be5b394c77a37aac00abbcf583e5235d1"
    sha256 cellar: :any, arm64_golden_gate: "f7599670126e8f3900d54cc643fca41f54d833696a73a7b4fea2ea0b14daff12"
    sha256 cellar: :any, arm64_tahoe:       "fc03e17d184447f74cde9d791e0ca0fa09f75303f6ae5d18947fc684830e9ef9"
    sha256 cellar: :any, arm64_sequoia:     "44cd31547f1ca8c83001428e1f8cf9e2ced701dc9283fab7a8ef5fc6b85572d3"
    sha256 cellar: :any, arm64_linux:       "2e7905c616100175c1ea4f3305dd849e68c5de924eb550d7c004fe1bcbb83f6a"
    sha256 cellar: :any, x86_64_linux:      "f48a01604b7f1b8f67cf2bbe05da40fef9ac9b1c89a18098e7b602a5b398a75d"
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
