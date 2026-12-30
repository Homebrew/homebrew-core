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
    manifest_sha256 "a525916117ace9d849cb77a90e74ba8a2b5b9538ee9464f1a621869703e7b0fe"
    sha256 cellar: :any, arm64_golden_gate: "7694fb25e17e49c1de5ee03a27867430a0a885eef5e4c7f5cdb7e9a63fc3a42d"
    sha256 cellar: :any, arm64_tahoe:       "7169eb3c90a60b577593e7a0b5bc8b204c47f2d11c8a03635160c420dcefb3a7"
    sha256 cellar: :any, arm64_sequoia:     "ca35559f10ec34aad6d99fb8240d28d63acd5228f14958185b296cb9ca632f9c"
    sha256 cellar: :any, arm64_linux:       "5949adf79d81da91940b3a46298f2eef6a453c45b34b51659712cfd54b981ee1"
    sha256 cellar: :any, x86_64_linux:      "cdf73dd98c561ac81a4825190a944313d9eedacddf4785047c0383bd44a24f8e"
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
