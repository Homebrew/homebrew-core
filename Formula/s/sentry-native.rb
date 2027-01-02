class SentryNative < Formula
  desc "Sentry SDK for C, C++ and native applications"
  homepage "https://docs.sentry.io/platforms/native/"
  url "https://github.com/getsentry/sentry-native/releases/download/0.17.8/sentry-native.zip"
  sha256 "3040e052b657edbb69401b00b21b31d381d7fbfce33576bd22f3e32f58d89401"
  license "MIT"
  revision 1

  bottle do
    manifest_sha256 "c05c251db69a18a638918b80070bac817c423d16a1d57328d2453e35ba475dac"
    sha256 cellar: :any, arm64_golden_gate: "b4075cfb57501125de39e34c84432c797dd876c2638f69e316403003465bab98"
    sha256 cellar: :any, arm64_tahoe:       "aace1c668dac3cc79ba2cd4a7b2b1a5ad62f38f14fcea7e2ba6d885efa715e85"
    sha256 cellar: :any, arm64_sequoia:     "781e1916366df4ff17015122c2d465a9b543d0d2c5d825924ed88085483df42d"
    sha256 cellar: :any, arm64_linux:       "74d70f11d23e6bfef48b31f8cff4c7e2749cbeaa9a6171a5322f3267330731a1"
    sha256 cellar: :any, x86_64_linux:      "a98528648d369455d7236183b723a5fad304d25ecd315e57c51f282e243e12b2"
  end

  depends_on "cmake" => :build

  uses_from_macos "curl"

  on_linux do
    depends_on "pkgconf" => :build
    depends_on "libunwind"
    depends_on "zlib-ng-compat"
  end

  allow_network_access! :test

  def install
    rm_r("vendor/libunwind")

    args = %w[
      -DSENTRY_BUILD_EXAMPLES=OFF
      -DSENTRY_BUILD_TESTS=OFF
    ]
    args << "-DSENTRY_LIBUNWIND_SYSTEM=ON" if OS.linux?

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <sentry.h>
      int main() {
        sentry_options_t *options = sentry_options_new();
        sentry_options_set_dsn(options, "https://ABC.ingest.us.sentry.io/123");
        sentry_init(options);
        sentry_close();
        return 0;
      }
    C

    system ENV.cc, "test.c", "-I#{HOMEBREW_PREFIX}/include", "-L#{HOMEBREW_PREFIX}/lib", "-lsentry", "-o", "test"
    system "./test"
  end
end
