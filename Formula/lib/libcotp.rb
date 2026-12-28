class Libcotp < Formula
  desc "C library that generates TOTP and HOTP"
  homepage "https://github.com/paolostivanin/libcotp"
  url "https://github.com/paolostivanin/libcotp/archive/refs/tags/v4.3.0.tar.gz"
  sha256 "ee727c977a0052ea26b567656068e436549dd4b05655bfc886bccc9adb8080f6"
  license "Apache-2.0"
  head "https://github.com/paolostivanin/libcotp.git", branch: "master"

  bottle do
    manifest_sha256 "bc0bddbf7eded887716de919c2bda01385e164990dfd2bf624968d5849c2e9bb"
    sha256 cellar: :any, arm64_golden_gate: "28dc9b5390ac00148cfdffc55750dbd449cbcc78479b5f28ebfe334844a89d4c"
    sha256 cellar: :any, arm64_tahoe:       "9d6e43e0ba19f2a2381fd23b6a14cd8a4e31213d8e2c6d851699706fea94a70b"
    sha256 cellar: :any, arm64_sequoia:     "13fd4fb9055a41d7b5a3abeada1562166b6e6ffcf875069e0d6a289f8400c328"
    sha256 cellar: :any, arm64_linux:       "1ceb3af2d06ef5226accabd35806fc685031152d69216bc20629dfcdfee1f606"
    sha256 cellar: :any, x86_64_linux:      "280bace85fa38ba958888ff63e76e958b6ef9345244031413d1510ed504969bd"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "libgcrypt"

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <stdio.h>
      #include <stdlib.h>
      #include <string.h>
      #include <cotp.h>

      int main() {
        const char *K = "12345678901234567890";
        const int64_t counter[] = {59, 1111111109, 1111111111, 1234567890, 2000000000, 20000000000};

        cotp_error_t cotp_err;
        char *K_base32 = base32_encode(K, strlen(K)+1, &cotp_err);

        cotp_error_t err;
        for (int i = 0; i < 6; i++) {
          printf("%s\\n", get_totp_at(K_base32, counter[i], 8, 30, COTP_SHA1, &err));
        }

        free(K_base32);
        return 0;
      }
    C
    system ENV.cc, "test.c", "-I#{include}", "-L#{lib}", "-lcotp", "-o", "test"

    expected_output = %w[94287082 07081804 14050471 89005924 69279037 65353130]
    assert_equal expected_output, shell_output("./test").split("\n")
  end
end
