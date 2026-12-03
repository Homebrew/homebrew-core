class AwsCIo < Formula
  desc "Event driven framework for implementing application protocols"
  homepage "https://github.com/awslabs/aws-c-io"
  url "https://github.com/awslabs/aws-c-io/archive/refs/tags/v1.1.4.tar.gz"
  sha256 "61940296eab29fdfc2b3d8c8c53f78ae7fed238cc7182588964427b62adfe22f"
  license "Apache-2.0"
  compatibility_version 3

  bottle do
    manifest_sha256 "b3ec8eb48c3b770037dcae55145f8df1fcb558fc9f344ee411a74904c125fbd3"
    sha256 cellar: :any, arm64_golden_gate: "d6763de39bedaa0f6bb9f192ce1ef2748edc1d29ff5d383b005e096db8b1cda9"
    sha256 cellar: :any, arm64_tahoe:       "aa309d9f08d3bd0c7cd68f85b6a031da53e6f15298b0dd700f547ed008a9f983"
    sha256 cellar: :any, arm64_sequoia:     "9b3f44204a4bc1057d27f35f0ed139cd416cb12a7acc3059f699c6c6aaf99c00"
    sha256 cellar: :any, arm64_linux:       "09bf2623d146b25975a8a6f39caf1d54911ba8181ee14fd2d1733c5aaf67ee2e"
    sha256 cellar: :any, x86_64_linux:      "28217468357d613dcf639311026e69a7c4a26fd38f91a8631539ccc642070014"
  end

  depends_on "cmake" => :build
  depends_on "aws-c-cal"
  depends_on "aws-c-common"
  depends_on "s2n"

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
      #include <aws/io/io.h>
      #include <aws/io/retry_strategy.h>
      #include <aws/common/allocator.h>
      #include <aws/common/error.h>
      #include <assert.h>

      int main(void) {
        struct aws_allocator *allocator = aws_default_allocator();
        aws_io_library_init(allocator);

        struct aws_retry_strategy *retry_strategy = aws_retry_strategy_new_no_retry(allocator, NULL);
        assert(NULL != retry_strategy);

        int rv = aws_retry_strategy_acquire_retry_token(retry_strategy, NULL, NULL, NULL, 0);
        assert(rv == AWS_OP_ERR);
        assert(aws_last_error() == AWS_IO_RETRY_PERMISSION_DENIED);

        aws_retry_strategy_release(retry_strategy);
        aws_io_library_clean_up();
        return 0;
      }
    C
    system ENV.cc, "test.c", "-o", "test", "-L#{lib}", "-laws-c-io",
                   "-L#{formula_opt_lib("aws-c-common")}", "-laws-c-common"
    system "./test"
  end
end
