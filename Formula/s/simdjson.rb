class Simdjson < Formula
  desc "SIMD-accelerated C++ JSON parser"
  homepage "https://simdjson.org"
  url "https://github.com/simdjson/simdjson/archive/refs/tags/v5.5.0.tar.gz"
  sha256 "303efabe8349b54ff0cb01e2b90d95a5df818680aaa203961d71b0d99a4673ea"
  license "Apache-2.0"
  compatibility_version 6
  head "https://github.com/simdjson/simdjson.git", branch: "master"

  bottle do
    manifest_sha256 "ac3ef84c5a4e912af5f059c1813b7763ab75b7b898976112ec2daa7acad9b175"
    sha256 cellar: :any, arm64_golden_gate: "54504ae30e561958c44d1bd9688bff18ef1f1626aca3ef09ddaee3cc149378f5"
    sha256 cellar: :any, arm64_tahoe:       "e923874f0290eee08bd4911b12fdfc734dadf938bfd30086cbca6f2ca92ba701"
    sha256 cellar: :any, arm64_sequoia:     "2bf29f7fddb92575ad174394481a676855538c34aad7ba941b89166cddcc0f33"
    sha256 cellar: :any, arm64_linux:       "08d97161ef1ab8199ad2dd74bf46272a85fc2074e4cd026fe30a6b932cda9877"
    sha256 cellar: :any, x86_64_linux:      "dd31e9d9f604be8559db09b06555d326611d9061badda67eb61f590ee16ab108"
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
