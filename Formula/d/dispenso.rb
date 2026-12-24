class Dispenso < Formula
  desc "High-performance C++ library for parallel programming"
  homepage "https://github.com/facebookincubator/dispenso"
  url "https://github.com/facebookincubator/dispenso/archive/refs/tags/v1.8.0.tar.gz"
  sha256 "06314caad6db1ff7aebb64c6435c79f6968b71b3af80d4d843c88c8536cb0fdc"
  license "MIT"

  bottle do
    manifest_sha256 "2ce7c266f12511d0b113a99799983ecb7acce5fb3097575aa50535d5e1684b3b"
    sha256 cellar: :any, arm64_golden_gate: "94e28dab7cb75aa2aec2147a7e7b36a282007b26bd87db23190ec9915bc36d51"
    sha256 cellar: :any, arm64_tahoe:       "5b0bee7a481f645699ff52ba468c3dc7cf52c37fc17bd94a251683e0cf01730e"
    sha256 cellar: :any, arm64_sequoia:     "847389860c6c00996d712636173d29e5731d40264f7d5abde9580064ac6976e9"
    sha256 cellar: :any, arm64_linux:       "1a010e2196cf1a79042263dc256f3b02d4bba4d40df4962c09d4eb91a3f5c663"
    sha256 cellar: :any, x86_64_linux:      "97705e2d4325d7bed53cdba8b4ac00ec6ccea43d43726bfed8952c30043d95e7"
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
