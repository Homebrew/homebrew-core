class Quantumxx < Formula
  desc "Modern C++ quantum computing library"
  homepage "https://journals.plos.org/plosone/article?id=10.1371/journal.pone.0208073"
  url "https://github.com/softwareQinc/qpp/archive/refs/tags/v8.0.1.tar.gz"
  sha256 "6b44d24c44eeaef6eb7c5e26440a4655605e56907fa33f05cc68247a7e4498c0"
  license "MIT"
  head "https://github.com/softwareQinc/qpp.git", branch: "main"

  bottle do
    manifest_sha256 "1c9319aa33cce2988feb8c9b27d8c5b1540f59ffa191f1826587785867a32f39"
    sha256 cellar: :any_skip_relocation, all: "220ef5ae06d7300619d1b44773b644034d0d9af5fe53f99df2a582fd3a0c71e2"
  end

  depends_on "cmake" => [:build, :test]
  depends_on "eigen"
  depends_on "pybind11"

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build", "--target", "install"
  end

  test do
    (testpath/"CMakeLists.txt").write <<~CMAKE
      cmake_minimum_required(VERSION 3.20)
      project(qpp_test LANGUAGES CXX)

      set(CMAKE_CXX_STANDARD_REQUIRED ON)
      set(CMAKE_CXX_STANDARD 17)

      find_package(qpp REQUIRED)
      add_executable(qpp_test qpp_test.cpp)
      target_link_libraries(qpp_test PRIVATE qpp::qpp)
    CMAKE
    (testpath/"qpp_test.cpp").write <<~CPP
      #include <iostream>
      #include <qpp/qpp.hpp>

      int main() {
          using namespace qpp;
          std::cout << disp(transpose(0_ket)) << std::endl;
      }
    CPP
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    assert_equal "1  0", shell_output("./build/qpp_test").chomp
  end
end
