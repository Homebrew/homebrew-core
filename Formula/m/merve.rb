class Merve < Formula
  desc "C++ lexer for extracting named exports from CommonJS modules"
  homepage "https://github.com/nodejs/merve"
  url "https://github.com/nodejs/merve/archive/refs/tags/v1.2.3.tar.gz"
  sha256 "22d237880c3037dae1373a940a5f2b31624aca58afad7efc3fd64232149264a7"
  license "Apache-2.0"
  revision 1
  compatibility_version 1

  bottle do
    manifest_sha256 "1cc52da536f921b7ff16571b9d03c0d73547ea0355caac712d7ca0fdb78f708e"
    sha256 cellar: :any, arm64_golden_gate: "1e8e7af6ca0d834a16d978b2a2f832e027bc6795079b2dd8355531c682a2f3cf"
    sha256 cellar: :any, arm64_tahoe:       "ec6b2ed0f3bf298442424f7d74eeff54e46862132a49af6f293a64357ba09f06"
    sha256 cellar: :any, arm64_sequoia:     "469030a3d1ac2ac841b48b826a9413b50f3d58c308144de5b535ddb2cbbbefcf"
    sha256 cellar: :any, arm64_linux:       "5134da1f80fa02f744d48a5522634bc73b1482c9ab14b7d40ae432fffb0992c2"
    sha256 cellar: :any, x86_64_linux:      "abcf2b156feac66a0a37c7aa02158b0d99f2606034106dc9549f0d7d82ec8e33"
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
