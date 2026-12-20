class Libcbor < Formula
  desc "CBOR protocol implementation for C and others"
  homepage "https://github.com/PJK/libcbor"
  url "https://github.com/PJK/libcbor/archive/refs/tags/v0.15.2.tar.gz"
  sha256 "e11834e757f856d28a4a576611cf6fc3c8cdbcc8be0398900bebe700dbf17008"
  license "MIT"
  compatibility_version 3

  bottle do
    manifest_sha256 "9a65879c132dc567a2d644107aea33bfc583d0d45930c677fcc277da37c542af"
    sha256 cellar: :any, arm64_golden_gate: "ccffa2724f2b8358634699a4ce6fc0b6d265fa6241ab71a4886775f985541121"
    sha256 cellar: :any, arm64_tahoe:       "c4c4c07a5ec5f9d568f479d21b63675074f5d2b40a27d5a4142320588de35f1c"
    sha256 cellar: :any, arm64_sequoia:     "629e2cc2ea52973c02e04f3ca64d322cb8de3c527822163605b3ae092ce79fae"
    sha256 cellar: :any, arm64_linux:       "c57ae654d30dab3bfdd796f8a2b86251a1afbc57fdb1d03c5ed2d50b0db82ad5"
    sha256 cellar: :any, x86_64_linux:      "17f85b60ec9b7f8510db73c60dc66910f5dc4f1223da9f931e584da85f721c43"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    args = %w[
      -DWITH_EXAMPLES=OFF
      -DBUILD_SHARED_LIBS=ON
    ]

    system "cmake", "-S", ".", "-B", "builddir", *args, *std_cmake_args
    system "cmake", "--build", "builddir"
    system "cmake", "--install", "builddir"
  end

  test do
    (testpath/"example.c").write <<~C
      #include "cbor.h"
      #include <stdio.h>

      int main() {
        printf("Hello from libcbor %s\\n", CBOR_VERSION);
        printf("Pretty-printer support: %s\\n", CBOR_PRETTY_PRINTER ? "yes" : "no");
        printf("Buffer growth factor: %f\\n", (float) CBOR_BUFFER_GROWTH);
      }
    C

    system ENV.cc, "-std=c99", "example.c", "-o", "test", "-L#{lib}", "-lcbor"
    system "./test"
  end
end
