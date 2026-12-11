class DyldHeaders < Formula
  desc "Header files for the dynamic linker"
  homepage "https://opensource.apple.com/"
  url "https://github.com/apple-oss-distributions/dyld/archive/refs/tags/dyld-1378.tar.gz"
  sha256 "509c8b081153a7b9ff08d6ddf0a681c0ab5190e1e336ef2e9748b801bdb9c59e"
  license "APSL-2.0"

  bottle do
    manifest_sha256 "afeec53f2900a1a1972fbea8235f9d9515c6dabe223e4a3b7a9b16241c78aca5"
    sha256 cellar: :any_skip_relocation, all: "89c13839ace58295a6094d1813c757e1521712be77c60c86cbda9ed2e8f3e180"
  end

  keg_only :provided_by_macos

  deny_network_access!

  def install
    include.install Dir["include/*"]
  end

  test do
    (testpath/"test.c").write <<~C
      #include <stdio.h>
      #include <mach-o/fixup-chains.h>

      int main(void) {
        struct dyld_chained_fixups_header header = { .fixups_version = 0, .imports_format = DYLD_CHAINED_IMPORT };
        printf("%zu %u %d\\n", sizeof(header), header.imports_format, DYLD_CHAINED_PTR_ARM64E);
        return 0;
      }
    C

    system ENV.cc, "test.c", "-I#{include}", "-o", "test"
    assert_equal "28 1 1", shell_output("./test").strip
  end
end
