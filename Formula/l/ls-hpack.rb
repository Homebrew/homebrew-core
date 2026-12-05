class LsHpack < Formula
  desc "HTTP/2 HPACK header compression library"
  homepage "https://github.com/litespeedtech/ls-hpack"
  url "https://github.com/litespeedtech/ls-hpack/archive/refs/tags/v2.4.0.tar.gz"
  sha256 "2139dda7f4f45b6d4217ca8a2307104df05497a887a40fa6f4a6da65799c56ce"
  license "MIT"

  bottle do
    manifest_sha256 "9e0c921799649cf1b730f047aa8e7b241cbb5c9958912d295444535a559b8f59"
    sha256 cellar: :any, arm64_golden_gate: "b61824263191d0c5807ed36c7cd735c4d5561e685d1d8c2d85e8ac2214454e95"
    sha256 cellar: :any, arm64_tahoe:       "aad03d86a64f6fea82b7bc3d82a4ec57b5761d428c31bb0758f5b2298fdc328f"
    sha256 cellar: :any, arm64_sequoia:     "046ea4a0ac59f613fbfdc91caac4f283c4c027aa2e2196baaec9388187f70adf"
    sha256 cellar: :any, arm64_linux:       "f4bd1aae4b925fbe4d0a72308bf44eb6a887e65cf0e581e6f8cb112276b5f029"
    sha256 cellar: :any, x86_64_linux:      "8afa89800af507c6cb9dedd8142553e0737de67f5bf1b075384d5b19a4298231"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    # Upstream has no install() rules in CMakeLists, so install artifacts manually.
    # https://github.com/litespeedtech/ls-hpack/issues/21
    system "cmake", "-S", ".", "-B", "build",
                  "-DCMAKE_BUILD_TYPE=Release",
                  "-DCMAKE_POLICY_VERSION_MINIMUM=3.5",
                  "-DSHARED=1",
                  "-DLSHPACK_XXH=1",
                  *std_cmake_args
    system "cmake", "--build", "build"

    lib.install "build/#{shared_library("libls-hpack")}"
    include.install "lshpack.h", "lsxpack_header.h"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <assert.h>
      #include <lshpack.h>

      int main(void) {
        struct lshpack_dec dec;
        lshpack_dec_init(&dec);
        lshpack_dec_cleanup(&dec);
        assert(LSHPACK_MAJOR_VERSION >= 2);
        return 0;
      }
    C

    system ENV.cc, "test.c", "-I#{include}", "-L#{lib}", "-lls-hpack", "-o", "test"
    system "./test"
  end
end
