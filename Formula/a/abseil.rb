class Abseil < Formula
  desc "C++ Common Libraries"
  homepage "https://abseil.io"
  url "https://github.com/abseil/abseil-cpp/archive/refs/tags/20260817.0.tar.gz"
  sha256 "f7e05179df39c45434cad433f5783840bb3788ef322976f9138bc6b72b3a107d"
  license "Apache-2.0"
  compatibility_version 3
  head "https://github.com/abseil/abseil-cpp.git", branch: "master"

  bottle do
    rebuild 2
    manifest_sha256 "671c03af7d783dd2cbba685c9f214b5fc5687b2b586888f52786cc60ef2ec2ec"
    sha256 cellar: :any, arm64_golden_gate: "ef98deb27b0ef7862d3e165c4f1af970cf58755894f0fe269cc495390f79d5cf"
    sha256 cellar: :any, arm64_tahoe:       "c495b6607319fc943d633191d65344021320f6a1c355fff2c54fdd3bf62608c8"
    sha256 cellar: :any, arm64_sequoia:     "2a8221ad3915a2cc44dcfa1161703684f45cdf4553f53541b01823a9bb8ed704"
    sha256 cellar: :any, arm64_linux:       "3ead1cc3a5b263bef95600dbab4ba13774489a91ef521fb6df1724e061b30313"
    sha256 cellar: :any, x86_64_linux:      "6dea888d16304b96a1a0daf107f9ce755c502e046d8dde0c0fbb00a2bf0abde9"
  end

  depends_on "cmake" => [:build, :test]
  depends_on "googletest" => :build # For test helpers

  deny_network_access!

  def install
    ENV.runtime_cpu_detection

    # Install test helpers.
    args = %w[
      -DABSL_BUILD_TEST_HELPERS=ON
      -DABSL_USE_EXTERNAL_GOOGLETEST=ON
      -DABSL_FIND_GOOGLETEST=ON
      -DCMAKE_CXX_STANDARD=17
      -DBUILD_SHARED_LIBS=ON
      -DABSL_PROPAGATE_CXX_STD=ON
      -DABSL_ENABLE_INSTALL=ON
    ]
    # Reduce overlinking to improve load performance
    # TODO: try monolithic libraries to improve further
    args << "-DCMAKE_SHARED_LINKER_FLAGS=-Wl,-dead_strip_dylibs" if OS.mac?

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"hello_world.cc").write <<~CPP
      #include <iostream>
      #include <string>
      #include <vector>
      #include "absl/strings/str_join.h"

      int main() {
        std::vector<std::string> v = {"foo","bar","baz"};
        std::string s = absl::StrJoin(v, "-");
        std::cout << "Joined string: " << s << "\\n";
      }
    CPP
    (testpath/"CMakeLists.txt").write <<~CMAKE
      cmake_minimum_required(VERSION 4.0)
      project(my_project)
      find_package(absl REQUIRED)
      add_executable(hello_world hello_world.cc)
      target_link_libraries(hello_world absl::strings)
    CMAKE
    system "cmake", testpath
    system "cmake", "--build", testpath, "--target", "hello_world"
    assert_equal "Joined string: foo-bar-baz\n", shell_output("#{testpath}/hello_world")
  end
end
