class Merve < Formula
  desc "C++ lexer for extracting named exports from CommonJS modules"
  homepage "https://github.com/nodejs/merve"
  url "https://github.com/nodejs/merve/archive/refs/tags/v1.2.4.tar.gz"
  sha256 "b1658109e8b8163f49ce2a334f5f825f42d5a3f4ad9b4b356bb0ec4c9f98807d"
  license "Apache-2.0"
  revision 1
  compatibility_version 1

  bottle do
    manifest_sha256 "5b7a7e7d1cf90960aec5640d11cd88ceff9a0bc90efe256146f7266fc96cca8f"
    sha256 cellar: :any, arm64_golden_gate: "d5baa26c5c34842efbb2a38e4fc1c70d96f801ebd1c90da3d7855c4bfb9ab438"
    sha256 cellar: :any, arm64_tahoe:       "38dea9de605ef53b65401c2c922c67a4ec38297eb9c5f80cd748e0bc378b4846"
    sha256 cellar: :any, arm64_sequoia:     "05be77f695b7a595e840439ae9c74b5fef12261c59b19a941879a797cafbfe53"
    sha256 cellar: :any, arm64_linux:       "b4b3879c8e5726cea4da7e08a96990ce5ba12a1a55c9c809b5c6cadda78f85d9"
    sha256 cellar: :any, x86_64_linux:      "200b44db8bc3c7ea7b7ff6fbda52bb815a8afdea377ca7c7ba26bcfa384fd2b2"
  end

  depends_on "cmake" => :build
  depends_on "simdutf"

  deny_network_access!

  def install
    args = %w[
      -DMERVE_TESTING=OFF
      -DMERVE_USE_SIMDUTF=ON
      -DBUILD_SHARED_LIBS=ON
      -DCMAKE_BUILD_WITH_INSTALL_RPATH=ON
    ]
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args, *args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test-merv.c").write <<~'C'
      #include "merve_c.h"
      #include <stdio.h>
      #include <string.h>

      int main(void) {
        const char *source = "exports.foo = 1;\nexports.bar = 2;\n";
        merve_analysis result = merve_parse_commonjs(source, strlen(source), NULL);
        merve_string export_name;

        if (!result || !merve_is_valid(result)) return 1;

        export_name = merve_get_export_name(result, 1);
        printf("%zu %.*s %u\n",
               merve_get_exports_count(result),
               (int) export_name.length, export_name.data,
               merve_get_export_line(result, 1));
        merve_free(result);
        return 0;
      }
    C
    system ENV.cc, "test-merv.c", "-I#{include}", "-L#{lib}", "-lmerve", "-o", "test-merv"
    assert_equal "2 bar 2\n", shell_output("./test-merv")
  end
end
