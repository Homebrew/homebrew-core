class Folly < Formula
  desc "Collection of reusable C++ library artifacts developed at Facebook"
  homepage "https://github.com/meta/folly"
  url "https://github.com/meta/folly/archive/refs/tags/v2026.12.14.00.tar.gz"
  sha256 "87cf12bf04802351507e9da47633d14dc9bbca6c0bd293c7742d2d730543f6ee"
  license "Apache-2.0"
  revision 1
  compatibility_version 1
  head "https://github.com/meta/folly.git", branch: "main"

  bottle do
    manifest_sha256 "d96c1092935c29c4272bc2e3e1e955cc659a0fe17af5e19c40b0dae327d1901e"
    sha256 cellar: :any, arm64_golden_gate: "a3622e022390c3b0f9b47e7be0b4e1b42e026c7e805e756defe1c769f4716de0"
    sha256 cellar: :any, arm64_tahoe:       "b2c697512229611a46162ef149547c7750a6b6a89f672c12717e56fe1b07a54f"
    sha256 cellar: :any, arm64_sequoia:     "ce40ebc3132c748f2062f323e0af3c28662e44c6b623fc68156ea6fb493ff906"
    sha256 cellar: :any, arm64_linux:       "69df0b961f4479ba7155267e28340b38c746e22126c9bce45f17c2d6951de7dd"
    sha256 cellar: :any, x86_64_linux:      "6867250a7fb2335be361fb2ad0e92742e725472d713dde5137e6608e5813539c"
  end

  depends_on "cmake" => :build
  depends_on "fast_float" => :build
  depends_on "pkgconf" => :build
  depends_on "boost"
  depends_on "fmt"
  depends_on "gflags"
  depends_on "glog"
  depends_on "libevent"
  depends_on "libsodium"
  depends_on "lz4"
  depends_on "openssl@4"
  depends_on "snappy"
  depends_on "xz"
  depends_on "zstd"

  uses_from_macos "bzip2"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    args = %w[
      -DFOLLY_USE_JEMALLOC=OFF
    ]

    system "cmake", "-S", ".", "-B", "build/shared",
                    "-DBUILD_SHARED_LIBS=ON",
                    "-DCMAKE_INSTALL_RPATH=#{rpath}",
                    *args, *std_cmake_args
    system "cmake", "--build", "build/shared"
    system "cmake", "--install", "build/shared"

    system "cmake", "-S", ".", "-B", "build/static",
                    "-DBUILD_SHARED_LIBS=OFF",
                    *args, *std_cmake_args
    system "cmake", "--build", "build/static"
    lib.install "build/static/libfolly.a", "build/static/folly/libfollybenchmark.a"
  end

  test do
    (testpath/"test.cc").write <<~CPP
      #include <folly/FBVector.h>
      int main() {
        folly::fbvector<int> numbers({0, 1, 2, 3});
        numbers.reserve(10);
        for (int i = 4; i < 10; i++) {
          numbers.push_back(i * 2);
        }
        assert(numbers[6] == 12);
        return 0;
      }
    CPP
    system ENV.cxx, "-std=c++20", "test.cc", "-I#{include}", "-L#{lib}", "-lfolly", "-o", "test"
    system "./test"
  end
end
