class FastFloat < Formula
  desc "Fast and exact implementation of the C++ from_chars functions for number types"
  homepage "https://fastfloat.github.io/fast_float/"
  url "https://github.com/fastfloat/fast_float/archive/refs/tags/v9.0.2.tar.gz"
  sha256 "9626c2e310e0ae2f96efb971ccfa612c92fe9a3a4b13620098bf95feaf9b25a6"
  license "Apache-2.0"
  compatibility_version 2
  head "https://github.com/fastfloat/fast_float.git", branch: "main"

  bottle do
    manifest_sha256 "7db69e66f6d6658e4949255c9e5f020010e37f065012b6f1679de2b81f14c200"
    sha256 cellar: :any_skip_relocation, all: "c1755c3be1fb28e6feaeaf1cd70725c36fc0710f3debf11e94a6d33b0072c31a"
  end

  depends_on "cmake" => :build

  conflicts_with "thors-anvil", because: "thors-anvil ships its own copy of fast_float"

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test-fast-float.cc").write <<~CPP
      #include "fast_float/fast_float.h"
      #include <iostream>

      int main() {
          const std::string input =  "3.1416 xyz ";
          double result;
          auto answer = fast_float::from_chars(input.data(), input.data()+input.size(), result);
          if(answer.ec != std::errc()) { std::cerr << "parsing failure\\n"; return EXIT_FAILURE; }
          std::cout << "parsed the number " << result << std::endl;
          return EXIT_SUCCESS;
      }
    CPP

    ENV.append_to_cflags "-I#{include}"

    system "make", "test-fast-float"
    output = shell_output("./test-fast-float")

    assert_match "parsed the number", output
    refute_match "parsing failure", output
  end
end
