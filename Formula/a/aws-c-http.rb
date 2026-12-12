class AwsCHttp < Formula
  desc "C99 implementation of the HTTP/1.1 and HTTP/2 specifications"
  homepage "https://github.com/awslabs/aws-c-http"
  url "https://github.com/awslabs/aws-c-http/archive/refs/tags/v1.3.2.tar.gz"
  sha256 "53ba85f1df94d885a84f65d2a4ead0d3a1a440844453168a60934cdeab0c3ac6"
  license "Apache-2.0"
  compatibility_version 5

  bottle do
    manifest_sha256 "2237f38542d9b150ee7648ef09fd4cf00e2b979c1c33e1c90f5a4268067095ef"
    sha256 cellar: :any, arm64_golden_gate: "3de34aaeee37b60e1badc303656ba44ff02911b2242a3137363da763aa20a8a1"
    sha256 cellar: :any, arm64_tahoe:       "befd715f01d9a2f136dbc4505803ec7aec3803d1f00124b0e7f39b2af13163da"
    sha256 cellar: :any, arm64_sequoia:     "9c515e3b8b034458b79ab70806024e6c61f9f231c3970a9f3f700c1a65602e25"
    sha256 cellar: :any, arm64_linux:       "91d502d3e07a748dde08b0df19fd0de6d8bd540d619dcc8e8a0c4c5e28579c69"
    sha256 cellar: :any, x86_64_linux:      "212bdaccb5fa0b566e3c2ba546f2e7f93aa398c4494137f65a26b2cc515c95bb"
  end

  depends_on "cmake" => :build
  depends_on "aws-c-cal"
  depends_on "aws-c-common"
  depends_on "aws-c-compression"
  depends_on "aws-c-io"

  deny_network_access!

  def install
    args = ["-DBUILD_SHARED_LIBS=ON"]
    # Avoid linkage to OpenSSL
    args << "-DCMAKE_SHARED_LINKER_FLAGS=-Wl,-dead_strip_dylibs" if OS.mac?

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <aws/common/allocator.h>
      #include <aws/common/error.h>
      #include <aws/http/request_response.h>
      #include <assert.h>

      int main(void) {
        struct aws_allocator *allocator = aws_default_allocator();
        struct aws_http_headers *headers = aws_http_headers_new(allocator);
        assert(NULL != headers);

        char name_src[] = "Host";
        char value_src[] = "example.com";

        assert(AWS_OP_SUCCESS ==
          aws_http_headers_add(headers, aws_byte_cursor_from_c_str(name_src), aws_byte_cursor_from_c_str(value_src)));
        assert(1 == aws_http_headers_count(headers));

        name_src[0] = 0;
        value_src[0] = 0;

        struct aws_http_header get;
        assert(AWS_OP_SUCCESS == aws_http_headers_get_index(headers, 0, &get));
        assert(aws_byte_cursor_eq_c_str(&get.name, "Host"));
        assert(aws_byte_cursor_eq_c_str(&get.value, "example.com"));

        aws_http_headers_release(headers);
        return 0;
      }
    C
    system ENV.cc, "test.c", "-o", "test", "-L#{lib}", "-laws-c-http",
                   "-L#{formula_opt_lib("aws-c-common")}", "-laws-c-common"
    system "./test"
  end
end
