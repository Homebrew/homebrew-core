class Libks < Formula
  desc "Foundational support for signalwire C products"
  homepage "https://github.com/signalwire/libks"
  url "https://github.com/signalwire/libks/archive/refs/tags/v2.1.0.tar.gz"
  sha256 "1e40d565e6a240eb3e767a50a759432ae1464ce1caa0116825d5d824e9a840ed"
  license all_of: [
    "MIT",
    "BSD-3-Clause", # src/ks_hash.c
    "HPND",         # src/ks_pool.c
    :public_domain, # src/ks_utf8.c, src/ks_printf.c
  ]
  compatibility_version 1
  head "https://github.com/signalwire/libks.git", branch: "master"

  bottle do
    rebuild 1
    manifest_sha256 "ea770878e9f8de6f90ba8fe6532b0f5b409a7450dc3c7f5b0f6122578e997b9f"
    sha256 cellar: :any, arm64_golden_gate: "870c27b97e0ac3a5f39302626b9a2baf3a46797c7a941b1729bf5153243856cd"
    sha256 cellar: :any, arm64_tahoe:       "53dacb9317391d6e56d0232e88c535e974f555a1670e60ef28d483b98dc6d7bd"
    sha256 cellar: :any, arm64_sequoia:     "d71afd5b25fc34c108a4e514fa351dfa320ccd83785708ccd659820cd8c7e24e"
    sha256 cellar: :any, arm64_linux:       "74667ce1c8b7edd3d0c2713262aa419e2dccf5731feb82c06b5e586096c34299"
    sha256 cellar: :any, x86_64_linux:      "758d72047f553ae1ebe489814f95dc15fdde7869e348c434ddbc9a687d12841a"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "openssl@4"

  on_linux do
    depends_on "libuuid"
  end

  deny_network_access!

  def install
    args = ["-DWITH_PACKAGING=OFF"]
    if OS.mac?
      sdk_path = MacOS.sdk_for_formula(self).path
      args << "-DUUID_ABS_LIB_PATH=#{sdk_path}/usr/lib/libSystem.tbd"
    end

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    # Part of https://github.com/signalwire/libks/blob/master/tests/testrealloc.c
    (testpath/"test.c").write <<~C
      #include <libks/ks.h>
      #include <assert.h>

      int main(void) {
        ks_pool_t *pool;
        uint32_t *buf = NULL;
        ks_init();
        ks_pool_open(&pool);
        buf = (uint32_t *)ks_pool_alloc(pool, sizeof(uint32_t) * 1);
        assert(buf != NULL);
        ks_pool_free(&buf);
        ks_pool_close(&pool);
        ks_shutdown();
        return 0;
      }
    C

    openssl = dep("openssl")
    system ENV.cc, "test.c", "-o", "test",
           "-I#{include}/libks2", "-I#{openssl.opt_include}",
           "-L#{lib}", "-L#{openssl.opt_lib}", "-lks2"
    system "./test"
  end
end
