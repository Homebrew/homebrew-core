class Blake3 < Formula
  desc "C implementation of the BLAKE3 cryptographic hash function"
  homepage "https://github.com/BLAKE3-team/BLAKE3"
  url "https://github.com/BLAKE3-team/BLAKE3/archive/refs/tags/1.8.9.tar.gz"
  sha256 "e5c4e4cc0cf38530aa34ed9db3579e0bcfb8a130029f724196a7e8ec9be69748"
  license any_of: ["CC0-1.0", "Apache-2.0"]
  compatibility_version 1

  bottle do
    manifest_sha256 "49ceb934b493ea7c1b1dd7ba4802658af89cabc096a178a10906b339e49b2451"
    sha256 cellar: :any, arm64_golden_gate: "9e88638790f2a52b916ecc517bb5c989bb7403f577d8443b0472e662d3b90692"
    sha256 cellar: :any, arm64_tahoe:       "4dc913baa9dec0f1b203665690e36a797fb0f45a7ca2a14abb63a2d5a949b4c3"
    sha256 cellar: :any, arm64_sequoia:     "d0af3a36567b2fd92d63161180d15485dc6ce223331fa18734fd823e1a63f914"
    sha256 cellar: :any, arm64_linux:       "22687f6d52a4b1d5047d81762d04d2110e17f8ca0a7eaa4d8cc4a76d51101a24"
    sha256 cellar: :any, x86_64_linux:      "0eac1c7d7193627efda89eed6a104850dce52e3dbcca8b601fb2005784c66d49"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    system "cmake", "-S", "c", "-B", "build", "-DBUILD_SHARED_LIBS=ON", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <errno.h>
      #include <stdio.h>
      #include <stdlib.h>
      #include <string.h>
      #include <unistd.h>

      #include <blake3.h>

      int main(void) {
        blake3_hasher hasher;
        blake3_hasher_init(&hasher);

        unsigned char buf[65536];
        while (1) {
          ssize_t n = read(STDIN_FILENO, buf, sizeof(buf));
          if (n > 0) {
            blake3_hasher_update(&hasher, buf, n);
          } else if (n == 0) {
            break; // end of file
          } else {
            fprintf(stderr, "read failed: %s\\n", strerror(errno));
            exit(1);
          }
        }

        uint8_t output[BLAKE3_OUT_LEN];
        blake3_hasher_finalize(&hasher, output, BLAKE3_OUT_LEN);

        for (size_t i = 0; i < BLAKE3_OUT_LEN; i++) {
          printf("%02x", output[i]);
        }
        printf("\\n");
        return 0;
      }
    C

    system ENV.cc, "test.c", "-I#{include}", "-L#{lib}", "-lblake3", "-o", "test"
    output = pipe_output("./test", "content\n", 0)
    assert_equal "df0c40684c6bda3958244ee330300fdcbc5a37fb7ae06fe886b786bc474be87e", output.strip
  end
end
