class Merve < Formula
  desc "C++ lexer for extracting named exports from CommonJS modules"
  homepage "https://github.com/nodejs/merve"
  url "https://github.com/nodejs/merve/archive/refs/tags/v1.2.4.tar.gz"
  sha256 "b1658109e8b8163f49ce2a334f5f825f42d5a3f4ad9b4b356bb0ec4c9f98807d"
  license "Apache-2.0"
  revision 1
  compatibility_version 1

  bottle do
    manifest_sha256 "b4acc7d141639ff1b3b334ca931c84976180fdaf19c5d425302dd7adbd30a1d7"
    sha256 cellar: :any, arm64_golden_gate: "ec25ee909d540cebbb79363d602b242786303c29dc372058890bbe451048c93c"
    sha256 cellar: :any, arm64_tahoe:       "dc4edb4b471f41a0541c31f8fada6e2170e60043b19413b3f7a85bb7323cbf1c"
    sha256 cellar: :any, arm64_sequoia:     "00e271ca57183de3cbf6fadc871a9201311721546df6168056a4984821f75c2e"
    sha256 cellar: :any, arm64_linux:       "dc35d56abac09bd8e4912412f5078f101d0dd2b5c8104fca2eea0ade8a6a85e5"
    sha256 cellar: :any, x86_64_linux:      "fa65e5ddd0932721c90381884bd47002821f07e2c6a03ab48d3fda823ca2f907"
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
