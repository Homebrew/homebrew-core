class Folly < Formula
  desc "Collection of reusable C++ library artifacts developed at Facebook"
  homepage "https://github.com/meta/folly"
  url "https://github.com/meta/folly/archive/refs/tags/v2026.11.30.00.tar.gz"
  sha256 "38b3f75741595be23eb136e88bd888ada29efa860c94927e1b3d43514b9706f3"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/meta/folly.git", branch: "main"

  bottle do
    manifest_sha256 "714e66b50e6baf093eae254ec84ed29b372c06bedc1e68c74aa27bbe005ace1f"
    sha256 cellar: :any, arm64_golden_gate: "9820b710d578d9781f40bc0130132c941d7094bcfa28ae9063ccf7e7d9a2df3f"
    sha256 cellar: :any, arm64_tahoe:       "e9c6b55d1088958b2dc9b1ad2ed1c55f464caf4486b7df7abb95d880eb327485"
    sha256 cellar: :any, arm64_sequoia:     "35c5c667d18314e0f6548d19a17066e7860ed11a39807b3f0e5e1428c5887d6c"
    sha256 cellar: :any, arm64_linux:       "d1821ba1cce384707698d5d0334971e93f9c8ff9dc3d808281274830045ca534"
    sha256 cellar: :any, x86_64_linux:      "6ca2b8dfbe68691216eefa63a2b13ccfd97b18da2e44ccf6df36ec4a28f7062a"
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
