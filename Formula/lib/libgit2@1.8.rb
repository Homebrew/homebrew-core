class Libgit2AT18 < Formula
  desc "C library of Git core methods that is re-entrant and linkable"
  homepage "https://libgit2.org/"
  url "https://github.com/libgit2/libgit2/archive/refs/tags/v1.8.8.tar.gz"
  sha256 "7d7fda403c2ede8adc351332725e4ae0fa0aff55b41e30638cd9d03338f7e36f"
  license "GPL-2.0-only" => { with: "GCC-exception-2.0" }

  livecheck do
    url :stable
    regex(/^v?(1\.8(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "ad5595935bbde67bcf229a9758c3543ef29c416695f5532b48cbb0dfaba99041"
    sha256 cellar: :any, arm64_golden_gate: "2e8a1012c6b9263de4cdc3a4eeae2d307428b7e02e2cf7ca895e7fe17cde0c3b"
    sha256 cellar: :any, arm64_tahoe:       "7d7d7a8fc4119a2a8d024885d97aa1daa39dcea1354ecfb9689e82c2105f3295"
    sha256 cellar: :any, arm64_sequoia:     "b36384aa79c34333cff0d23f0fb2284785edffc8b931795dda5a5fa11034bd4a"
    sha256 cellar: :any, arm64_linux:       "bce9bbd31a69d84f00d6049cc4c39746167f450c37f2c275e6326a945eb4801b"
    sha256 cellar: :any, x86_64_linux:      "620444c8645debc173cf4a81c00d6cffb5d607b6c66759002f93a392d87e0024"
  end

  keg_only :versioned_formula

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "libssh2"

  on_linux do
    depends_on "openssl@4" # Uses SecureTransport on macOS.
    depends_on "zlib-ng-compat"
  end

  deny_network_access!
  def install
    args = %w[-DBUILD_EXAMPLES=OFF -DBUILD_TESTS=OFF -DUSE_SSH=ON -DUSE_BUNDLED_ZLIB=OFF]

    system "cmake", "-S", ".", "-B", "build", "-DBUILD_SHARED_LIBS=ON", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    system "cmake", "-S", ".", "-B", "build-static", "-DBUILD_SHARED_LIBS=OFF", *args, *std_cmake_args
    system "cmake", "--build", "build-static"
    lib.install "build-static/libgit2.a"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <git2.h>
      #include <assert.h>

      int main(int argc, char *argv[]) {
        int options = git_libgit2_features();
        assert(options & GIT_FEATURE_SSH);
        return 0;
      }
    C
    libssh2 = Formula["libssh2"]
    flags = %W[
      -I#{include}
      -I#{libssh2.opt_include}
      -L#{lib}
      -lgit2
    ]
    system ENV.cc, "test.c", "-o", "test", *flags
    system "./test"
  end
end
