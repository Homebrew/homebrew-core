class AwsCrtCpp < Formula
  desc "C++ wrapper around the aws-c-* libraries"
  homepage "https://github.com/awslabs/aws-crt-cpp"
  url "https://github.com/awslabs/aws-crt-cpp/archive/refs/tags/v0.44.7.tar.gz"
  sha256 "3e107a0a2769a8dc1a25219d5b4b504d10d5a38bdd4cc41f02c042b270a33642"
  license "Apache-2.0"
  revision 1
  compatibility_version 1

  bottle do
    manifest_sha256 "49a443677f1efab3f8615c61420804ad8ce56073736a80b13e60b8aade3041f4"
    sha256 cellar: :any, arm64_golden_gate: "e40c0959d713844bbf828651950811448e22d3a4166c0b98ad33cce3313235ff"
    sha256 cellar: :any, arm64_tahoe:       "12d6e297410c498b1f2a683ec7a5a1e14d95f582c64183603304bf0ba94adb91"
    sha256 cellar: :any, arm64_sequoia:     "59271f6aa1637ef9d6d06523484e6cd0c571a7054bb39d76282ccf5c8a04e2d0"
    sha256 cellar: :any, arm64_linux:       "b25bbe213024def0d8b5b88f95282154672f1000cf2355f0bfcb72616d9d8be3"
    sha256 cellar: :any, x86_64_linux:      "cc0394eb8cc5e421071d2976eebbceca0687c2f7dca9f6119bc45fd8b4921e44"
  end

  depends_on "cmake" => :build
  depends_on "aws-c-auth"
  depends_on "aws-c-cal"
  depends_on "aws-c-common"
  depends_on "aws-c-event-stream"
  depends_on "aws-c-http"
  depends_on "aws-c-io"
  depends_on "aws-c-mqtt"
  depends_on "aws-c-s3"
  depends_on "aws-c-sdkutils"
  depends_on "aws-checksums"

  deny_network_access!

  def install
    args = %W[
      -DBUILD_DEPS=OFF
      -DBUILD_SHARED_LIBS=ON
      -DCMAKE_MODULE_PATH=#{formula_opt_lib("aws-c-common")}/cmake
    ]
    # Avoid linkage to `aws-c-compression`
    args << "-DCMAKE_SHARED_LINKER_FLAGS=-Wl,-dead_strip_dylibs" if OS.mac?

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <aws/crt/Allocator.h>
      #include <aws/crt/Api.h>
      #include <aws/crt/Types.h>
      #include <aws/crt/checksum/CRC.h>

      int main() {
        Aws::Crt::ApiHandle apiHandle(Aws::Crt::DefaultAllocatorImplementation());
        uint8_t data[32] = {0};
        Aws::Crt::ByteCursor dataCur = Aws::Crt::ByteCursorFromArray(data, sizeof(data));
        assert(0x190A55AD == Aws::Crt::Checksum::ComputeCRC32(dataCur));
        return 0;
      }
    CPP
    system ENV.cxx, "-std=c++11", "test.cpp", "-o", "test", "-L#{lib}", "-laws-crt-cpp"
    system "./test"
  end
end
