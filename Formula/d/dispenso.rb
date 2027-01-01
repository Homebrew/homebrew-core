class Dispenso < Formula
  desc "High-performance C++ library for parallel programming"
  homepage "https://github.com/facebookincubator/dispenso"
  url "https://github.com/facebookincubator/dispenso/archive/refs/tags/v2.0.0.tar.gz"
  sha256 "53a5581b2d852de2c5684c677efd1484295670f3224ae58b7dfc55aaa845a793"
  license "MIT"

  bottle do
    manifest_sha256 "36e199fb137fdee4ba061116e042b7e5398b8e20d9892c3ce0b3d28502c4fa02"
    sha256 cellar: :any, arm64_golden_gate: "ffec062cedc683524a63dc930aea169fa359ed4a3c6c53f829df5430d709116f"
    sha256 cellar: :any, arm64_tahoe:       "4eadb55755457588adf87240a41ae11b1eb967ce65cd6b20611ccd7ca5463a22"
    sha256 cellar: :any, arm64_sequoia:     "03d9b7ba0af4e317d6f65193d6666f4bc8b060f135fc0bde62339fe0a19a092b"
    sha256 cellar: :any, arm64_linux:       "305bf57afe79ebe6a23d933c886515e2fcdbcaf24433823aae5cea010026e51a"
    sha256 cellar: :any, x86_64_linux:      "46486ae470125095daa208c09ef9461380072686e176594de0c3e8d8a6c4862b"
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
