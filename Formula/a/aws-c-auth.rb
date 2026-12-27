class AwsCAuth < Formula
  desc "C99 library implementation of AWS client-side authentication"
  homepage "https://github.com/awslabs/aws-c-auth"
  url "https://github.com/awslabs/aws-c-auth/archive/refs/tags/v1.2.1.tar.gz"
  sha256 "daa1d37710b49be8e2a7c49776d8899c3378d4602f4e758f6adc8bc9339dd943"
  license "Apache-2.0"
  compatibility_version 5

  bottle do
    manifest_sha256 "43c84271e346b961238ef059edee514e51159b2ad1fe85db5702868dc56f75ea"
    sha256 cellar: :any, arm64_golden_gate: "2b912e3b7cbc242040586e37d9f15d33c05f2d62311e8c72ae1a9520626811d9"
    sha256 cellar: :any, arm64_tahoe:       "02dfcec414b3a79d63d464512c11c8d5f23a2ab26bd99fadd793bf9d06e8d54d"
    sha256 cellar: :any, arm64_sequoia:     "4ddd1ad7f420715990c4282f49ec45cd22bcccdba2f4303ed9b065f5ae937633"
    sha256 cellar: :any, arm64_linux:       "e0506ce884c6305ff1961d6cfff3c0053d1937f054ab12ad709fccd9975993e4"
    sha256 cellar: :any, x86_64_linux:      "190a0552f1bc2a63d170840ac7204135078c6a41537209bb812c7a54bbbf09f6"
  end

  depends_on "cmake" => :build
  depends_on "aws-c-cal"
  depends_on "aws-c-common"
  depends_on "aws-c-http"
  depends_on "aws-c-io"
  depends_on "aws-c-sdkutils"

  deny_network_access!

  def install
    args = ["-DBUILD_SHARED_LIBS=ON"]
    # Avoid linkage to `aws-c-compression`
    args << "-DCMAKE_SHARED_LINKER_FLAGS=-Wl,-dead_strip_dylibs" if OS.mac?

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <aws/auth/credentials.h>
      #include <aws/common/allocator.h>
      #include <assert.h>

      int main(void) {
        struct aws_allocator *allocator = aws_default_allocator();
        struct aws_credentials *credentials = aws_credentials_new_anonymous(allocator);

        assert(NULL != credentials);
        assert(aws_credentials_is_anonymous(credentials));
        assert(NULL == aws_credentials_get_access_key_id(credentials).ptr);
        assert(NULL == aws_credentials_get_secret_access_key(credentials).ptr);
        assert(NULL == aws_credentials_get_session_token(credentials).ptr);

        aws_credentials_release(credentials);
        return 0;
      }
    C
    system ENV.cc, "test.c", "-o", "test", "-L#{lib}", "-laws-c-auth",
                   "-L#{formula_opt_lib("aws-c-common")}", "-laws-c-common"
    system "./test"
  end
end
