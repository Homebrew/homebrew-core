class AwsCrtCpp < Formula
  desc "C++ wrapper around the aws-c-* libraries"
  homepage "https://github.com/awslabs/aws-crt-cpp"
  url "https://github.com/awslabs/aws-crt-cpp/archive/refs/tags/v0.44.7.tar.gz"
  sha256 "3e107a0a2769a8dc1a25219d5b4b504d10d5a38bdd4cc41f02c042b270a33642"
  license "Apache-2.0"
  revision 1
  compatibility_version 1

  bottle do
    manifest_sha256 "33f11e507a8d3cff4d36387fe8078d9c83fb6fb6d6a70426e40d37c14eb3a2ce"
    sha256 cellar: :any, arm64_golden_gate: "0af1b8accd3dd039b940b2d6b745edf2dc0a15915bb4e59d1422b028789343ab"
    sha256 cellar: :any, arm64_tahoe:       "d4950b134017066d3e565ee1584409e8ae0b5da84996454270ae1d72c2d0cc37"
    sha256 cellar: :any, arm64_sequoia:     "cc164b44bb8a01d729f7ea3e52312d4bcbcc99e3ea54dd5d05ce9d32b87ca473"
    sha256 cellar: :any, arm64_linux:       "781b5f7a9bb05a6f3e7212ee95042f21bfc893b4b5a2a1e3494c490b43ba6f1c"
    sha256 cellar: :any, x86_64_linux:      "37fc85d29b4e2e547914dcbc0db002b325f63b3099e27e0b0a910057a7b1bea8"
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
