class AwsCrtCpp < Formula
  desc "C++ wrapper around the aws-c-* libraries"
  homepage "https://github.com/awslabs/aws-crt-cpp"
  url "https://github.com/awslabs/aws-crt-cpp/archive/refs/tags/v0.44.8.tar.gz"
  sha256 "015b76be64f9015371f36255a22b7c7292dc194cc28501de6e2ae20ee74837f4"
  license "Apache-2.0"
  compatibility_version 1

  bottle do
    manifest_sha256 "35b370578746288ead9871f6a0e9652d205f2974289b5af592df17bce8e2d69c"
    sha256 cellar: :any, arm64_golden_gate: "8a41ce87d3685c88bb0786ec795f41f03956800380866363ec1fa4703d053580"
    sha256 cellar: :any, arm64_tahoe:       "0252fcb5f4cf7143fd1e123f0ee8bcd33c56dbb86d1a38838873b22ba6dd6bae"
    sha256 cellar: :any, arm64_sequoia:     "b70b1bc18ee28a0ddc49218fa88429e88e9aa50789da17a90ffcc50cad649c0f"
    sha256 cellar: :any, arm64_linux:       "df06d6c980289e6f9357f7da6e264619886acbdf9a11261589a1f59181aacae0"
    sha256 cellar: :any, x86_64_linux:      "8a40d31749539fe4379b41dff68dd47c1b91ad95f0ee24b4147cb3c6dc3dc5a3"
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
