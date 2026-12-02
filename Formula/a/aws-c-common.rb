class AwsCCommon < Formula
  desc "Core c99 package for AWS SDK for C"
  homepage "https://github.com/awslabs/aws-c-common"
  url "https://github.com/awslabs/aws-c-common/archive/refs/tags/v1.0.7.tar.gz"
  sha256 "ba77547aba0da9b4ed3d652cccab79cfd40fa7a6fa031f63f02e927b55567269"
  license "Apache-2.0"
  compatibility_version 2

  bottle do
    manifest_sha256 "b6c5f82e34a3ac3b707a3c1df86aa4f727a9659d6fc904a1e30d2f0184526f9a"
    sha256 cellar: :any, arm64_golden_gate: "e1d506e327bb602d11d1888a5c3a809002fea6894c4683944c75acb23ff16db9"
    sha256 cellar: :any, arm64_tahoe:       "2feb834e60a4f8dd0e185c0d8442ff24ee362309559d098381ed5a959cfa18e3"
    sha256 cellar: :any, arm64_sequoia:     "a23ae0f09d60484923376b06f054aef7ff8496ae24447bd295946934489cb855"
    sha256 cellar: :any, arm64_linux:       "6f8ce93074d4f1028383051fb06fc75383960d737d8b12d2f07e8bcfbf30d39f"
    sha256 cellar: :any, x86_64_linux:      "963b0972567256401fbc4c96650f8f536650d9a281677c2e28f53c4218b32475"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", "-DBUILD_SHARED_LIBS=ON", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <aws/common/uuid.h>
      #include <aws/common/byte_buf.h>
      #include <aws/common/error.h>
      #include <assert.h>

      int main(void) {
        struct aws_uuid uuid;
        assert(AWS_OP_SUCCESS == aws_uuid_init(&uuid));

        uint8_t uuid_array[AWS_UUID_STR_LEN] = {0};
        struct aws_byte_buf uuid_buf = aws_byte_buf_from_array(uuid_array, sizeof(uuid_array));
        uuid_buf.len = 0;

        assert(AWS_OP_SUCCESS == aws_uuid_to_str(&uuid, &uuid_buf));
        uint8_t zerod_buf[AWS_UUID_STR_LEN] = {0};
        assert(AWS_UUID_STR_LEN - 1 == uuid_buf.len);
        assert(0 != memcmp(zerod_buf, uuid_array, sizeof(uuid_array)));

        return 0;
      }
    C
    system ENV.cc, "test.c", "-o", "test", "-L#{lib}", "-laws-c-common"
    system "./test"
  end
end
