class AwsCS3 < Formula
  desc "C99 library implementation for communicating with the S3 service"
  homepage "https://github.com/awslabs/aws-c-s3"
  url "https://github.com/awslabs/aws-c-s3/archive/refs/tags/v1.5.3.tar.gz"
  sha256 "9069da9247ccc121e04af3681e95650d76e358643320e3e94da67046a5d17131"
  license "Apache-2.0"
  revision 1
  compatibility_version 8

  bottle do
    manifest_sha256 "41a18a13dea7df3d62f114f58c60b8f728c910b84dd6fcb6adc296a58fecde82"
    sha256 cellar: :any, arm64_golden_gate: "a35ca9c9bee1492dcec7518c2e644b7d6ac98ceb74fa0c233cc6f95f9a296218"
    sha256 cellar: :any, arm64_tahoe:       "53fd4478edcf5cb3b6647cabdbd12a744d07dc8ebb8f45ece76964d171e9c0b9"
    sha256 cellar: :any, arm64_sequoia:     "574c2b22f93becf9cba173cb3b0296b52bd90b83e0feae3112482bc689295f92"
    sha256 cellar: :any, arm64_linux:       "f38e901a1163f1d53fb0d11c1ebf7c7599a770be42499c11db2a9fddba75c4f5"
    sha256 cellar: :any, x86_64_linux:      "1dbfe4ef4e9b7e7cdab02f77af9fd2f416a95c9953ba2ea3332e434ccc46f995"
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
