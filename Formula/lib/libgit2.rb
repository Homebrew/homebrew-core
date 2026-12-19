class Libgit2 < Formula
  desc "C library of Git core methods that is re-entrant and linkable"
  homepage "https://libgit2.org/"
  url "https://github.com/libgit2/libgit2/archive/refs/tags/v2.0.0.tar.gz"
  sha256 "8abf4c52a1494031a50ba2e9627027dee21a0c8b146b83b4c913eec21d9782f5"
  license "GPL-2.0-only" => { with: "GCC-exception-2.0" }
  compatibility_version 2
  head "https://github.com/libgit2/libgit2.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "b92e9c5179da535f139995dc8a4d9efa59d74d6727d20a39de02511a9a637f98"
    sha256 cellar: :any, arm64_golden_gate: "d5fe3f0b3f14178fa9edb7601e53a6cd234c9401457b8cd4ea0b7e90cfb6aab4"
    sha256 cellar: :any, arm64_tahoe:       "d53409b11dad1931fd46f46119ae5cd451f5ec45ce1ee75b59e3acaeaa5a1fd8"
    sha256 cellar: :any, arm64_sequoia:     "f14c21a70916c772078c3540fc76698cc7dbdff8efb3b92e663632b47a8f086c"
    sha256 cellar: :any, arm64_linux:       "3e6867e3c28b62f5faacedf9f57653e05d898db06351ccfbf2868b932fcad1d0"
    sha256 cellar: :any, x86_64_linux:      "8fd4f8136afa9e0609a6b78c6faf0a00f7e3091e864f50b4adbdc6bc452fc833"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "libssh2"
  depends_on "llhttp"
  depends_on "openssl@4"

  on_linux do
    depends_on "pcre2" # Uses regcomp_l on macOS which needs xlocale.h
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    # Remove bundled libraries
    rm_r(Dir["deps/*"] - ["deps/ntlmclient", "deps/reftable", "deps/xdiff"])

    args = %w[
      -DBUILD_EXAMPLES=OFF
      -DBUILD_TESTS=OFF
      -DUSE_BUNDLED_ZLIB=OFF
      -DUSE_HTTPS=OpenSSL
      -DUSE_HTTP_PARSER=llhttp
      -DUSE_SSH=ON
    ]
    if OS.linux?
      args << "-DUSE_REGEX=pcre2"
      # Avoid opportunistic linkage with `krb5`
      args << "-DUSE_AUTH_NEGOTIATE=OFF"
    end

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
        assert(options & GIT_FEATURE_HTTPS);
        assert(options & GIT_FEATURE_SSH);
        return 0;
      }
    C
    flags = %W[
      -I#{include}
      -I#{formula_opt_include("libssh2")}
      -L#{lib}
      -lgit2
    ]
    system ENV.cc, "test.c", "-o", "test", *flags
    system "./test"
  end
end
