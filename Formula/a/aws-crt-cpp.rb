class AwsCrtCpp < Formula
  desc "C++ wrapper around the aws-c-* libraries"
  homepage "https://github.com/awslabs/aws-crt-cpp"
  url "https://github.com/awslabs/aws-crt-cpp/archive/refs/tags/v0.44.9.tar.gz"
  sha256 "ab8f5c784f604c0fe2c56322297f36d376bb3779e9f61e348f6ec5a0688129d2"
  license "Apache-2.0"
  compatibility_version 1

  bottle do
    manifest_sha256 "5b5abdb104ec0426f428a33a06e6b673fe26fe3d046f7193fbd95a4d459865b7"
    sha256 cellar: :any, arm64_golden_gate: "f524a9ca5acfc45187e2061d7693ad4fe38c2c6e1cc745f7219f888cb9da5d17"
    sha256 cellar: :any, arm64_tahoe:       "2914d01112c9e7e7e1d1f6e0d496c6da168cd7f308cb2a5acf72d8313e1e9550"
    sha256 cellar: :any, arm64_sequoia:     "08aad13c0870f2958b02ba183c4089d1bc1c87e3449de02c0a7cf95009873431"
    sha256 cellar: :any, arm64_linux:       "bb89218ef070279acf9ebdb83a3ffdaa4675df937bddad669b648ef9984d948f"
    sha256 cellar: :any, x86_64_linux:      "3379523ec177c086a957d01531eefb7149139a07badc596e96e57008a8f0173b"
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
