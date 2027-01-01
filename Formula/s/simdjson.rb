class Simdjson < Formula
  desc "SIMD-accelerated C++ JSON parser"
  homepage "https://simdjson.org"
  url "https://github.com/simdjson/simdjson/archive/refs/tags/v5.6.1.tar.gz"
  sha256 "376812f4f80689f085514720f69196fb22a8db839eb64e77c6b8f1e5bd63e742"
  license "Apache-2.0"
  compatibility_version 7
  head "https://github.com/simdjson/simdjson.git", branch: "master"

  bottle do
    manifest_sha256 "7d8fd5e85a27703adb37472759a07b33a0f0fb1cd549d4ef1a09379dd57e4da4"
    sha256 cellar: :any, arm64_golden_gate: "8dc187d0836728f2b5854b6eb0e605497f062a0da62a26ab178104b590f36992"
    sha256 cellar: :any, arm64_tahoe:       "26c42599eb33e0771c14ce18a1f70ca5793c6736713c1b35e57003195b6be289"
    sha256 cellar: :any, arm64_sequoia:     "fddad40b73da6b1c663f2fd531c7c5b9e0de273e8007cafd58db733f6e443f8a"
    sha256 cellar: :any, arm64_linux:       "9eb8b7f42019047acd9c6be444408891c0df289568cb8527b18f8ae3b4f15d11"
    sha256 cellar: :any, x86_64_linux:      "95d929101ae29d1a964a03ece5c91a79c1596f55a70d3c3f7df5b0879ae36642"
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
