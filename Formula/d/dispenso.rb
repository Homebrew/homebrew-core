class Dispenso < Formula
  desc "High-performance C++ library for parallel programming"
  homepage "https://github.com/facebookincubator/dispenso"
  url "https://github.com/facebookincubator/dispenso/archive/refs/tags/v1.7.0.tar.gz"
  sha256 "b79da1abfb2fe3bf51043976bb62db516da9d1b22f0415d1f80e3cb601a26a37"
  license "MIT"

  bottle do
    manifest_sha256 "65a246393553cce33e0783da6f896a457a048bf063916a09f9d74980a70719c8"
    sha256 cellar: :any, arm64_golden_gate: "96eb86b7e0c3bf7f110c962abce5b019304677be608b62670a31f2111098d89b"
    sha256 cellar: :any, arm64_tahoe:       "8ceeeca7dbb7b1a5556c9ca7ec8b7658359e52cd836d9b0181feeea5b7d3aa32"
    sha256 cellar: :any, arm64_sequoia:     "2d540159e8982846580e6b3637830883c3f988eb2953bf803e7c8068bd0987d1"
    sha256 cellar: :any, arm64_linux:       "fbb4b3cf341fe7b2fa719f728bcad5dd42f9dfcd0c4d526012b4e2de52f3054b"
    sha256 cellar: :any, x86_64_linux:      "1dff759af57ff94b92ac25d5e5355eabf072bde5560e34d28ff82fcef3abe3e1"
  end

  depends_on "cmake" => [:build, :test]

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build",
                    "-DDISPENSO_BUILD_TESTS=OFF",
                    "-DDISPENSO_BUILD_BENCHMARKS=OFF",
                    *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <dispenso/parallel_for.h>
      #include <atomic>
      #include <cstdlib>

      int main() {
          std::atomic<int> sum(0);
          dispenso::parallel_for(0, 100, [&sum](int i) {
              sum += i + 1;
          });
          return sum.load() == 5050 ? EXIT_SUCCESS : EXIT_FAILURE;
      }
    CPP

    (testpath/"CMakeLists.txt").write <<~CMAKE
      cmake_minimum_required(VERSION 3.16)
      project(test_dispenso CXX)
      find_package(Dispenso REQUIRED)
      add_executable(test_dispenso test.cpp)
      target_link_libraries(test_dispenso Dispenso::dispenso)
    CMAKE

    system "cmake", "-S", ".", "-B", "build", "-DCMAKE_CXX_STANDARD=14", *std_cmake_args
    system "cmake", "--build", "build"
    system "./build/test_dispenso"
  end
end
