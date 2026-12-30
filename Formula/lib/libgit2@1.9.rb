class Libgit2AT19 < Formula
  desc "C library of Git core methods that is re-entrant and linkable"
  homepage "https://libgit2.org/"
  url "https://github.com/libgit2/libgit2/archive/refs/tags/v1.9.8.tar.gz"
  sha256 "392a850a06ae1810364c0bbdf0c7c25c969a0b9191455a44c256b8c65d4fa4ff"
  license "GPL-2.0-only" => { with: "GCC-exception-2.0" }
  compatibility_version 1

  livecheck do
    url :stable
    regex(/^v?(1\.9(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "116b1e2119473f870796307937611898461c3276463879cb9c817e154858b5f9"
    sha256 cellar: :any, arm64_golden_gate: "1e5634132315c9c7bf3bdb2b2f4ef56a687f623c08ca7137937e4b1f0d6a95b7"
    sha256 cellar: :any, arm64_tahoe:       "203084a3ccebf22952e4e042f07b2f67e07122c24da909f4520e2eaf692a55c9"
    sha256 cellar: :any, arm64_sequoia:     "743dbcaf5c97e2f8009e4cd6c476fab43c88b2690afa35709aa934d8e8c556d7"
    sha256 cellar: :any, arm64_linux:       "51639267347d547ce6f972b07bb5402c0b67c5b670deeedd75f9785da7765804"
    sha256 cellar: :any, x86_64_linux:      "604b60b7480969543f49f5a057d7cb76ace65a761d5bd038a6b84282675af3bd"
  end

  keg_only :versioned_formula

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
    rm_r(Dir["deps/*"] - ["deps/ntlmclient", "deps/xdiff"])

    args = %w[
      -DBUILD_EXAMPLES=OFF
      -DBUILD_TESTS=OFF
      -DUSE_BUNDLED_ZLIB=OFF
      -DUSE_HTTPS=OpenSSL
      -DUSE_HTTP_PARSER=llhttp
      -DUSE_SSH=ON
    ]
    args << "-DREGEX_BACKEND=pcre2" if OS.linux?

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
