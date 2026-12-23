class Libaegis < Formula
  desc "Portable C implementations of the AEGIS family of encryption algorithms"
  homepage "https://github.com/aegis-aead/libaegis"
  url "https://github.com/aegis-aead/libaegis/archive/refs/tags/0.10.8.tar.gz"
  sha256 "e56d26abf40f37ea09a4735cac5b48ec17bdcc4d3e78c06adbe903155e5daf70"
  license "MIT"

  bottle do
    manifest_sha256 "61261900ee6d99b5dbe75833a8e054f4112355c85e8a8fc142a0fe6b6cd6680f"
    sha256 cellar: :any, arm64_golden_gate: "29a0e1ca8f5b175237294b09464c56b71b59212f643df80b46edfd418c076a66"
    sha256 cellar: :any, arm64_tahoe:       "11275d31a64dae2d5c6238d614f94286f90d8090effb2e07ca0b872dde69f973"
    sha256 cellar: :any, arm64_sequoia:     "3f5499fb1247233deabbf7168c43bcbd815f4b190421833f5758c9d43b85fc38"
    sha256 cellar: :any, arm64_linux:       "6749237e4713aaa821d47bce6d493422bc877d4c89d4f073cb31ad7f2f8abe0e"
    sha256 cellar: :any, x86_64_linux:      "039002f9d7b578479a8a355a02403942604924bc6a25750e4d50249ebaea7184"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    # The library contains multiple implementations, from which the most optimal is
    # selected at runtime, see https://github.com/aegis-aead/libaegis/blob/main/src/common/cpu.c
    ENV.runtime_cpu_detection

    system "cmake", "-S", ".", "-B", "build", "-DBUILD_SHARED_LIBS=ON", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.c").write <<~'C'
      #include <stdio.h>
      #include <aegis.h>

      int main() {
        int result = aegis_init();
        if (result != 0) {
          printf("aegis_init failed with result %d\n", result);
          return 1;
        } else {
          printf("aegis_init succeeded\n");
          return 0;
        }
      }
    C

    system ENV.cc, "test.c", "-I#{include}", "-L#{lib}", "-laegis", "-o", "test"
    system "./test"
  end
end
