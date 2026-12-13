class Simdjson < Formula
  desc "SIMD-accelerated C++ JSON parser"
  homepage "https://simdjson.org"
  url "https://github.com/simdjson/simdjson/archive/refs/tags/v5.4.1.tar.gz"
  sha256 "69441a278d01f834d3af21b6298ed7943afebfd04053b3830d584b2c4149f646"
  license "Apache-2.0"
  compatibility_version 5
  head "https://github.com/simdjson/simdjson.git", branch: "master"

  bottle do
    manifest_sha256 "56a59f6e22c5a4fef200fd12743aceef7502a03626740a5a8e0a2f885e6f1712"
    sha256 cellar: :any, arm64_golden_gate: "69c09aad3f8edc0fe860b090b95ebeb515bb314f23ffe25fc10f023d03067ca3"
    sha256 cellar: :any, arm64_tahoe:       "d59e009db1023168f2f67f608feb17b4cc1712d121b97856b19f382ac3ad2c40"
    sha256 cellar: :any, arm64_sequoia:     "18446d6e52b91ad3bb4acfb45bffea43a71248434fc1bc94ac9f0db7cb6ae529"
    sha256 cellar: :any, arm64_linux:       "b82cbb121c74cbe49d5d8308035edfafe7330d0d6518b5bac42332fe29b0c13f"
    sha256 cellar: :any, x86_64_linux:      "a95eabd349ea99eb0240ba5b141fa41e8ec51bf0ce6019b95f4cdf3c74f750cf"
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
