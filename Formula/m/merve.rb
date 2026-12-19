class Merve < Formula
  desc "C++ lexer for extracting named exports from CommonJS modules"
  homepage "https://github.com/nodejs/merve"
  url "https://github.com/nodejs/merve/archive/refs/tags/v1.2.3.tar.gz"
  sha256 "22d237880c3037dae1373a940a5f2b31624aca58afad7efc3fd64232149264a7"
  license "Apache-2.0"
  revision 1
  compatibility_version 1

  bottle do
    manifest_sha256 "6f89f750f941e6e71c814a5fec8f97b4ceec6fd5a796bd8c63f1e4692acb54b9"
    sha256 cellar: :any, arm64_golden_gate: "3b413446d7239488b57bba953ef459060877941f179f20355866df86acdba279"
    sha256 cellar: :any, arm64_tahoe:       "5311e0a87d47e37b449dd3d18a911253cd29ec0fddb78b12377053cfea694ec4"
    sha256 cellar: :any, arm64_sequoia:     "20dc53c36cac94c6058f95698dd24d3aec0a637ba42fa68e29f1899e4355eb16"
    sha256 cellar: :any, arm64_linux:       "651ee57eceb8d49413864ad80ba1ca55c05a9e78cd76b64ad42e32ea70096e93"
    sha256 cellar: :any, x86_64_linux:      "1e9ab60200306373230d129cbc66975e64bbf62d0d5f45e1236670aa5f440e94"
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
