class Libpulsar < Formula
  desc "Apache Pulsar C++ library"
  homepage "https://pulsar.apache.org/"
  url "https://www.apache.org/dyn/closer.lua?path=pulsar/pulsar-client-cpp-4.2.0/apache-pulsar-client-cpp-4.2.0.tar.gz"
  mirror "https://archive.apache.org/dist/pulsar/pulsar-client-cpp-4.2.0/apache-pulsar-client-cpp-4.2.0.tar.gz"
  sha256 "cc48a168dc44dc2f89122edd692c2919736c794564c8a71c6a7acff86ca2d315"
  license "Apache-2.0"
  revision 7

  bottle do
    manifest_sha256 "93c895b4c93d37dc5da533c27a8d7418d941e476a2c77d18f4f1d3a508adfcd5"
    sha256 cellar: :any, arm64_golden_gate: "4b8d18d34d5c78bcf2ff83cd97e2a56e4c346389a9b60dae6183eb7301e8e27b"
    sha256 cellar: :any, arm64_tahoe:       "15e7f6c6a4edad461271e5fb325bcf81514554362fddab15cfdb5bdc479564d6"
    sha256 cellar: :any, arm64_sequoia:     "6926c8d71b1e072399698c361560d11315f6120481d914852a38d8d6d613a6ea"
    sha256 cellar: :any, arm64_linux:       "ea65117c3d852c34865c793d895f0314cf5d06f5dec9dd7ad2a00ffd59b085f2"
    sha256 cellar: :any, x86_64_linux:      "21b88d99aaa8882af9f85701a00113c98526b183458c549b639af5c8c347e392"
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
