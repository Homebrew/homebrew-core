class Folly < Formula
  desc "Collection of reusable C++ library artifacts developed at Facebook"
  homepage "https://github.com/meta/folly"
  url "https://github.com/meta/folly/archive/refs/tags/v2026.12.07.00.tar.gz"
  sha256 "c34623572c60801282a6fd5ef46c5915e6680ed6ec3677fce356dcd71052126e"
  license "Apache-2.0"
  revision 1
  compatibility_version 1
  head "https://github.com/meta/folly.git", branch: "main"

  bottle do
    manifest_sha256 "484a89dc4b7db5bfab74fbb32679978a827a349a083445b8f75f79c0fe89dabf"
    sha256 cellar: :any, arm64_golden_gate: "39ff58fe3d2d11bbf0c921525aafde6cccaf31bebb635cfdbe7bf9fa992599a4"
    sha256 cellar: :any, arm64_tahoe:       "da85171a444ab443d77eacf6feda28fd76029070f50f2744668154318341ca74"
    sha256 cellar: :any, arm64_sequoia:     "a9ce7d711875a2eb22c262c71b6c2d6d1a2fee5dc8455c214640f6ad101e6911"
    sha256 cellar: :any, arm64_linux:       "dece36c45e596a5daf06fe0dca4f6c434ec13f0f111d6ff7d596c2b85d634057"
    sha256 cellar: :any, x86_64_linux:      "c9998961bd178162dbd18113ab50eb95913e5ae9234cb7938890f96fe61d159a"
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
