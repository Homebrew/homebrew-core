class Libpulsar < Formula
  desc "Apache Pulsar C++ library"
  homepage "https://pulsar.apache.org/"
  url "https://www.apache.org/dyn/closer.lua?path=pulsar/pulsar-client-cpp-4.2.0/apache-pulsar-client-cpp-4.2.0.tar.gz"
  mirror "https://archive.apache.org/dist/pulsar/pulsar-client-cpp-4.2.0/apache-pulsar-client-cpp-4.2.0.tar.gz"
  sha256 "cc48a168dc44dc2f89122edd692c2919736c794564c8a71c6a7acff86ca2d315"
  license "Apache-2.0"
  revision 8

  bottle do
    manifest_sha256 "84e45147a114ec06165670bb6a3bce98ebf2b561977627cd106412278df9b1a4"
    sha256 cellar: :any, arm64_golden_gate: "8289496740342de4ac14390cdf90290ec2fdd0100ca7542635ef4641ecdc84bd"
    sha256 cellar: :any, arm64_tahoe:       "0e5095e6578dd8409d1362fdc73abb7b2042d3c846798ce51ec943005ffe84e8"
    sha256 cellar: :any, arm64_sequoia:     "cf6724b82865061b05b414c9fb00355205781ef936b732209fa34f9590f5dd44"
    sha256 cellar: :any, arm64_linux:       "d9defd5c1e397c13b8eb3688eb672c7703cc9c2ee0fdd756cbba5647291aaf58"
    sha256 cellar: :any, x86_64_linux:      "4ea23e602f798f81ce074871a3d688aa0f8a3f24bdf71562eb0ff3c360c8b018"
  end

  depends_on "boost" => :build
  depends_on "cmake" => :build
  depends_on "pkgconf" => :build

  depends_on "openssl@4"
  depends_on "protobuf"
  depends_on "snappy"
  depends_on "zstd"

  uses_from_macos "curl"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  allow_network_access! :test

  def install
    openssl_prefix = dep("openssl").opt_prefix
    args = %W[
      -DBUILD_TESTS=OFF
      -DCMAKE_CXX_STANDARD=17
      -DOPENSSL_ROOT_DIR=#{openssl_prefix}
      -DUSE_ASIO=OFF
    ]
    # Avoid over-linkage to `abseil`.
    args << "-DCMAKE_SHARED_LINKER_FLAGS=-Wl,-dead_strip_dylibs" if OS.mac?

    system "cmake", "-S", ".", "build", *args, *std_cmake_args
    system "cmake", "--build", "build", "--target", "pulsarShared", "pulsarStatic"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.cc").write <<~CPP
      #include <pulsar/Client.h>

      int main (int argc, char **argv) {
        pulsar::Client client("pulsar://localhost:#{free_port}");
        return 0;
      }
    CPP

    system ENV.cxx, "-std=c++17", "test.cc", "-L#{lib}", "-lpulsar", "-o", "test"
    system "./test"
  end
end
