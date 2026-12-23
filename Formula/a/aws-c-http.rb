class AwsCHttp < Formula
  desc "C99 implementation of the HTTP/1.1 and HTTP/2 specifications"
  homepage "https://github.com/awslabs/aws-c-http"
  url "https://github.com/awslabs/aws-c-http/archive/refs/tags/v1.3.3.tar.gz"
  sha256 "2baec3b99d0154b2e9d40ae41d823e518b2ae0196268a6644e6b95a04d5da8d7"
  license "Apache-2.0"
  compatibility_version 5

  bottle do
    manifest_sha256 "3b32b05aec0c6da456448e97dc7f603c3467921fb89acdc1890e39abe21ea05f"
    sha256 cellar: :any, arm64_golden_gate: "e3bb09244dc683aae78cd0f3a0a7344a8136de6a3b91ed8caafccc135a668869"
    sha256 cellar: :any, arm64_tahoe:       "a80eced57e84d77f2ba427385869186a3e3c9db43400708c3f8eeb801d30af4f"
    sha256 cellar: :any, arm64_sequoia:     "221cf0cd0950a6236393d04a09ac3e74530b172bf313188af71816a74b768c8b"
    sha256 cellar: :any, arm64_linux:       "96279e8b2c3b8e70ac8f1d3a44ad1fc492aadef57a29b17f26c5e24a6c96f1d6"
    sha256 cellar: :any, x86_64_linux:      "4f4706f170d28489ab02aa2149c8ed1a5bc6e10e9edab02fcc809a68dc51b8df"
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
