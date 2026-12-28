class Utf8cpp < Formula
  desc "UTF-8 with C++ in a Portable Way"
  homepage "https://github.com/nemtrif/utfcpp"
  url "https://github.com/nemtrif/utfcpp/archive/refs/tags/v5.0.2.tar.gz"
  sha256 "604220addebc0728d1b63b5c9669a8eaadecfc9a87dd2fb1766d90328cd634e8"
  license "BSL-1.0"
  version_scheme 1
  compatibility_version 1

  bottle do
    manifest_sha256 "8e1aa99ef3d56e5f7582530e6f1d56453d9b8f44323cefc8a68017c00384b90a"
    sha256 cellar: :any_skip_relocation, all: "f64444fb1d01e7ca8c9e24c96b86986c28f47ec1bd8342ab36126705c8ed3e27"
  end

  depends_on "cmake" => [:build, :test]

  # Fix version reported by CMake
  patch do
    url "https://github.com/nemtrif/utfcpp/commit/11bfd2710f2d420a639cd0214b1a879f7d1443e9.patch?full_index=1"
    sha256 "21499e228cd666f5966f575bdb14ac27a669df368e4a0526a29c374f16f57860"
    type :unofficial
    resolves "https://github.com/nemtrif/utfcpp/pull/156"
  end

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    assert_match("PACKAGE_VERSION \"#{version}\"", (share/"utf8cpp/cmake/utf8cppConfigVersion.cmake").read)

    (testpath/"CMakeLists.txt").write <<~CMAKE
      cmake_minimum_required(VERSION 4.0 FATAL_ERROR)
      project(utf8_append LANGUAGES CXX)
      find_package(utf8cpp REQUIRED CONFIG)
      add_executable(utf8_append utf8_append.cpp)
    CMAKE

    (testpath/"utf8_append.cpp").write <<~CPP
      #include <utf8cpp/utf8.h>
      int main() {
        unsigned char u[5] = {0, 0, 0, 0, 0};
        utf8::append(0x0448, u);
        return (u[0] == 0xd1 && u[1] == 0x88 && u[2] == 0 && u[3] == 0 && u[4] == 0) ? 0 : 1;
      }
    CPP

    system "cmake", "-S", ".", "-B", "build", "-DCMAKE_PREFIX_PATH=#{opt_lib}", "-DCMAKE_VERBOSE_MAKEFILE=ON"
    system "cmake", "--build", "build"
    system "./build/utf8_append"
  end
end
