class FfcH < Formula
  desc "Single-header C99 accelerated float/double parsing"
  homepage "https://github.com/kolemannix/ffc.h"
  url "https://github.com/kolemannix/ffc.h/archive/refs/tags/v26.12.01.tar.gz"
  sha256 "93803fa8fda41a0b1f180b6e33452a4acde60891dcc8920c1cd7b97fbb06285d"
  license "Apache-2.0"
  head "https://github.com/kolemannix/ffc.h.git", branch: "main"

  bottle do
    manifest_sha256 "d3db2aaac4d76257515b5f5d985d9f856a92a03a5ad2496fe3f84d423a0fa3c9"
    sha256 cellar: :any_skip_relocation, all: "b36020fa6c65db97b5a322ffa2e9bda877ccb89009172ee4d15f57abbe7c62de"
  end

  depends_on "cmake" => [:build, :test]

  deny_network_access!

  def install
    args = %w[-DFETCHCONTENT_SOURCE_DIR_SUPPLEMENTAL_TEST_FILES=/dev/null] # unused
    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    # Header-only, so we don't need to do `cmake --build`.
    system "cmake", "--install", "build"
    # Ensure the CMake config file has a name that can be found by CMake.
    (lib/"cmake/ffc").install_symlink "ffcTargets.cmake" => "ffcConfig.cmake"
  end

  test do
    (testpath/"ffc-test.c").write <<~'C'
      #include <stdio.h>
      #include <string.h>

      #define FFC_IMPL
      #include "ffc.h"

      int main(void) {
         char *input = "-1234.0e10";
         ffc_outcome outcome;
         double d = ffc_parse_double_simple(strlen(input), input, &outcome);
         printf("%s is %f\n", input, d);

         char *int_input = "-42";
         int64_t out;
         ffc_parse_i64(strlen(int_input), int_input, 10, &out);
         printf("%s is %lld\n", int_input, out);

         return 0;
      }
    C

    system ENV.cc, "-I#{include}", "ffc-test.c", "-o", "ffc-test"
    system "./ffc-test"

    (testpath/"CMakeLists.txt").write <<~CMAKE
      cmake_minimum_required(VERSION 3.15)

      project(ffc_install_test LANGUAGES C)

      find_package(ffc REQUIRED)

      add_executable(ffc_install_test ffc-test.c)
      target_link_libraries(ffc_install_test PRIVATE ffc::ffc)
    CMAKE
    ENV.prepend_path "CMAKE_PREFIX_PATH", prefix
    system "cmake", "-S", ".", "-B", "build"
    system "cmake", "--build", "build"
    system "build/ffc_install_test"
  end
end
