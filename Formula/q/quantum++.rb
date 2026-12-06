class Quantumxx < Formula
  desc "Modern C++ quantum computing library"
  homepage "https://journals.plos.org/plosone/article?id=10.1371/journal.pone.0208073"
  url "https://github.com/softwareQinc/qpp/archive/refs/tags/v8.0.0.tar.gz"
  sha256 "fd58258fd9c15554713f43fad25ed2676f59a8c0df7fe7996c22d45ae3cb3eb2"
  license "MIT"
  head "https://github.com/softwareQinc/qpp.git", branch: "main"

  bottle do
    manifest_sha256 "caefd9734c4bc2dfcfd3b2e5a4ebbe84d069481435c073bd4bb46329775389f9"
    sha256 cellar: :any_skip_relocation, all: "0750d36e8676217a618b4f2ab85bb5a2f04a44cb88c7aa2243f8a11c807eeac9"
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
