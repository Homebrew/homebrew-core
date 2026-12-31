class Simdjson < Formula
  desc "SIMD-accelerated C++ JSON parser"
  homepage "https://simdjson.org"
  url "https://github.com/simdjson/simdjson/archive/refs/tags/v5.6.1.tar.gz"
  sha256 "376812f4f80689f085514720f69196fb22a8db839eb64e77c6b8f1e5bd63e742"
  license "Apache-2.0"
  compatibility_version 7
  head "https://github.com/simdjson/simdjson.git", branch: "master"

  bottle do
    manifest_sha256 "d916d4d7a28584584eb286ef2ea7e5dc49cb597df272fbd12aab02c965e47f34"
    sha256 cellar: :any, arm64_golden_gate: "42878e0dd5c2a9e56b31e75a413dfb41ce24c8453570f8e6ca21c79c44a8f0a2"
    sha256 cellar: :any, arm64_tahoe:       "bd484fa76efb8e13f1e26aa0ce30bccb6723b238bcbbb6c57df570d48dbd74d7"
    sha256 cellar: :any, arm64_sequoia:     "eea8f552da651b0cc9ce0217b25b274c8cf356d6479794e8cbac8a6f8b7f7b1d"
    sha256 cellar: :any, arm64_linux:       "2f0347c8693b55a3a9e35df742b0398f4849dd6e7cd6e8ba8bfbc6e5a5195605"
    sha256 cellar: :any, x86_64_linux:      "adcf60ed23f465e93f3a7b5c251f8a0e10e8bf5f76837fe884aec2c8fc5917e8"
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
