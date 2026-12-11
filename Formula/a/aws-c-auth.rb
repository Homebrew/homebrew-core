class AwsCAuth < Formula
  desc "C99 library implementation of AWS client-side authentication"
  homepage "https://github.com/awslabs/aws-c-auth"
  url "https://github.com/awslabs/aws-c-auth/archive/refs/tags/v1.2.0.tar.gz"
  sha256 "baab16c6d4b1ce0b2e77d3aef7ef2de766493e47506a78fdb198bd94d64d008e"
  license "Apache-2.0"
  compatibility_version 5

  bottle do
    manifest_sha256 "be9a1284e0f2555d6a32ef1b7962d249418c9f508852797e6bc45322cd2e240c"
    sha256 cellar: :any, arm64_golden_gate: "e38ae85c5a7cffa0b73c72f5c90446a9e2029909b2332bc3b275d77d7d9b007c"
    sha256 cellar: :any, arm64_tahoe:       "8c74f3b6da8175c4cf584eb067c114f8e8ff59cdd1efb83c295dd87ee31eec07"
    sha256 cellar: :any, arm64_sequoia:     "515f4f123f59769ccbd6c6631e7276816a1ae09f85de179199119dadf75fd388"
    sha256 cellar: :any, arm64_linux:       "43c736005ff9c9513a195f618e1ce568a065fa3ae4e3799e6dc659dfcff3486e"
    sha256 cellar: :any, x86_64_linux:      "70a25ba66f48382e819fda839d4d2b4501a76fdcdebc7e8789d72cedd2ba70e2"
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
