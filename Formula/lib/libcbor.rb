class Libcbor < Formula
  desc "CBOR protocol implementation for C and others"
  homepage "https://github.com/PJK/libcbor"
  url "https://github.com/PJK/libcbor/archive/refs/tags/v0.15.1.tar.gz"
  sha256 "c91d9ecbb5c85a019a0529350e5fc6c9b93375f39ae16b337059ca4fa520bc53"
  license "MIT"
  compatibility_version 3

  bottle do
    manifest_sha256 "22ab9a646e843a0eb4470366c341979dde4c4f6c487fbbfcd23cbceddb663c2f"
    sha256 cellar: :any, arm64_golden_gate: "c33676bdb94b36db66c14ec4bdc3e7256c7bebc3a1f8ae0759ae13ceb075f78c"
    sha256 cellar: :any, arm64_tahoe:       "505d0cbe465fd0b1ca7771477061ab984cefe943bb798a73b4d205546aaac947"
    sha256 cellar: :any, arm64_sequoia:     "756f13000e889e809db55d603e533796e971eff2a0065eec144aaa5373eac163"
    sha256 cellar: :any, arm64_linux:       "340aebf61e96d7bd1a62d72ea18792f668549f0dbe14959d1ef17c9c6cfaba0b"
    sha256 cellar: :any, x86_64_linux:      "1109fe4ee9e59e97ec27aa8a3bb69cb06bdfcaffbe79768c21a868720a6c5e81"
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
