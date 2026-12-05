class Simdjson < Formula
  desc "SIMD-accelerated C++ JSON parser"
  homepage "https://simdjson.org"
  url "https://github.com/simdjson/simdjson/archive/refs/tags/v5.4.0.tar.gz"
  sha256 "718fafd0e1f32e8be1a613b587924f6f2f1dfba172df55b0a2b2373b65817223"
  license "Apache-2.0"
  compatibility_version 5
  head "https://github.com/simdjson/simdjson.git", branch: "master"

  bottle do
    manifest_sha256 "a2e7d52319c43185c1fda10337944b8d72126798d35990ed07860c1206e71a41"
    sha256 cellar: :any, arm64_golden_gate: "7347d103546836e38742def42e2a835b40715aeba81a38c8a2b14e52ab8c2c92"
    sha256 cellar: :any, arm64_tahoe:       "517fd46856287e697008d46590434d7c4a9d86b15d0e952391a2c0df985ff4d3"
    sha256 cellar: :any, arm64_sequoia:     "66837e54c5c23135dfd8d8f8b17e0242f30133079589f6c3ba73e6980e50a680"
    sha256 cellar: :any, arm64_linux:       "71712f845436f3a0adcb261148f203f0b4b482bc1e821059916269e36c20cc3c"
    sha256 cellar: :any, x86_64_linux:      "a8cca3eb6272d10ba4471bbdc19b835a9bd2bf190b0bebc816f3350cc340addf"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build",
                    "-DBUILD_SHARED_LIBS=ON",
                    "-DSIMDJSON_BUILD_STATIC_LIB=ON",
                    *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.json").write({ name: "Homebrew", isNull: nil }.to_json)
    (testpath/"test.cpp").write <<~CPP
      #include <iostream>
      #include <simdjson.h>
      int main(void) {
        simdjson::dom::parser parser;
        simdjson::dom::element json = parser.load("test.json");
        std::cout << json["name"] << std::endl;
      }
    CPP

    system ENV.cxx, "test.cpp", "-std=c++11",
           "-I#{include}", "-L#{lib}", "-lsimdjson", "-o", "test"
    assert_equal "\"Homebrew\"\n", shell_output("./test")
  end
end
