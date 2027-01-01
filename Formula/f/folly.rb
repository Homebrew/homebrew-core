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
    manifest_sha256 "d7940afa92c569173914bbfd7ccc31f9218a1c9804400dd6b7efbf0caaf92f57"
    sha256 cellar: :any, arm64_golden_gate: "07743d4ec45af8e0caa5b1c83223b7748eae79599552bd1b82ed80e6fcc48988"
    sha256 cellar: :any, arm64_tahoe:       "d311759452a9a8dab275d5dac6dd93ad270241260ec65df322a53b72b0f12d50"
    sha256 cellar: :any, arm64_sequoia:     "01ad647abb6dcbdba33cada332c321d629561bf93ade7c4f8a76c342fde2b01f"
    sha256 cellar: :any, arm64_linux:       "ae75a7784eacf06249eb5843abeea0665a95037896427f1001c8755cbf5d7452"
    sha256 cellar: :any, x86_64_linux:      "9e1c33539f399ca63e9577e604a0c96dcaf0eddb35fb2879ff32d550caa49bef"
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
