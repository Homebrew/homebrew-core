class AwsCCommon < Formula
  desc "Core c99 package for AWS SDK for C"
  homepage "https://github.com/awslabs/aws-c-common"
  url "https://github.com/awslabs/aws-c-common/archive/refs/tags/v1.0.8.tar.gz"
  sha256 "b7942da05040ff10d14eabda68af03dfa75f20b483a88a58a06a8c0267fbcecb"
  license "Apache-2.0"
  compatibility_version 2

  bottle do
    manifest_sha256 "639081b23820b3a4022f7b9539e7042eff086141d3789b9a24e77be51e3c5e93"
    sha256 cellar: :any, arm64_golden_gate: "b9cd25fd24fc436735fd354d9485ef4322ffc142170b04deec5c152591a80480"
    sha256 cellar: :any, arm64_tahoe:       "f7d2d868a0738581f5e0c58ed25bd0fc59b0b61f5292149c61046ddf93b6a65c"
    sha256 cellar: :any, arm64_sequoia:     "bb86525de499ceec401649c1a79797f023fe5ba7bcd2444c7329c56fd33ec654"
    sha256 cellar: :any, arm64_linux:       "d155ada3394619ffd4952e620dedc5bfcceec224d67d80748d703c97fd28e4d6"
    sha256 cellar: :any, x86_64_linux:      "771be287d97b2366c4a134eeaecbb03e5b0f197a36f42f61c5bef6f28a3c885e"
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
