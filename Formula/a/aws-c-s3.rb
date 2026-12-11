class AwsCS3 < Formula
  desc "C99 library implementation for communicating with the S3 service"
  homepage "https://github.com/awslabs/aws-c-s3"
  url "https://github.com/awslabs/aws-c-s3/archive/refs/tags/v1.5.3.tar.gz"
  sha256 "9069da9247ccc121e04af3681e95650d76e358643320e3e94da67046a5d17131"
  license "Apache-2.0"
  revision 1
  compatibility_version 8

  bottle do
    manifest_sha256 "d67e1190f27792e5299272ff0f54f5f5f0d42d38a149703040115ab342b40533"
    sha256 cellar: :any, arm64_golden_gate: "bb0fd21fe94a319f2156d2ec75559f5ca2d50fd079cbd18e9b785cbb0c1b7ece"
    sha256 cellar: :any, arm64_tahoe:       "cd6f01109d81f0ec3b70aa5644be322f775e66c364e8ca809f28f555add75c60"
    sha256 cellar: :any, arm64_sequoia:     "b8990709e4cf9f42653ffecfe20b71ae00ea01553eba24b40df99982ffd89086"
    sha256 cellar: :any, arm64_linux:       "9443cb72421df3a8cbdc5d8dcf5d93f0e99e6c25ddaa922fec09d0eda497a320"
    sha256 cellar: :any, x86_64_linux:      "996479ee28f3c223c66eb352a9772461acff9b79c5876f1c6c8d75f5fb603963"
  end

  depends_on "cmake" => :build
  depends_on "aws-c-auth"
  depends_on "aws-c-cal"
  depends_on "aws-c-common"
  depends_on "aws-c-http"
  depends_on "aws-c-io"
  depends_on "aws-checksums"

  deny_network_access!

  def install
    args = ["-DBUILD_SHARED_LIBS=ON"]
    # Avoid linkage to `aws-c-compression` and `aws-c-sdkutils`
    args << "-DCMAKE_SHARED_LINKER_FLAGS=-Wl,-dead_strip_dylibs" if OS.mac?

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <aws/common/allocator.h>
      #include <aws/common/error.h>
      #include <aws/s3/s3.h>
      #include <aws/s3/s3_client.h>
      #include <assert.h>
      #include <string.h>

      int main(void) {
        struct aws_allocator *allocator = aws_default_allocator();
        aws_s3_library_init(allocator);

        assert(0 == strcmp("HeadObject", aws_s3_request_type_operation_name(AWS_S3_REQUEST_TYPE_HEAD_OBJECT)));

        for (enum aws_s3_request_type type = AWS_S3_REQUEST_TYPE_UNKNOWN + 1; type < AWS_S3_REQUEST_TYPE_MAX; ++type) {
          const char *operation_name = aws_s3_request_type_operation_name(type);
          assert(NULL != operation_name);
          assert(strlen(operation_name) > 1);
        }

        assert(NULL != aws_s3_request_type_operation_name(AWS_S3_REQUEST_TYPE_UNKNOWN));
        assert(0 == strcmp("", aws_s3_request_type_operation_name(AWS_S3_REQUEST_TYPE_UNKNOWN)));
        assert(0 == strcmp("", aws_s3_request_type_operation_name(AWS_S3_REQUEST_TYPE_MAX)));
        assert(0 == strcmp("", aws_s3_request_type_operation_name(-1)));

        aws_s3_library_clean_up();
        return 0;
      }
    C
    system ENV.cc, "test.c", "-o", "test", "-L#{lib}", "-laws-c-s3",
                   "-L#{formula_opt_lib("aws-c-common")}", "-laws-c-common"
    system "./test"
  end
end
