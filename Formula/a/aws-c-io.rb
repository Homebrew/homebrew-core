class AwsCIo < Formula
  desc "Event driven framework for implementing application protocols"
  homepage "https://github.com/awslabs/aws-c-io"
  url "https://github.com/awslabs/aws-c-io/archive/refs/tags/v1.1.3.tar.gz"
  sha256 "f7f66ee5ec6b8c959b61581fddaf390be3d0ef5dba8502985107184a6b339c92"
  license "Apache-2.0"
  compatibility_version 3

  bottle do
    manifest_sha256 "0fac1881a25582c70065acbf76fc7f2a92ad320274be659c68dee64e88b4ff61"
    sha256 cellar: :any, arm64_golden_gate: "b40a0307eaf80119e35bfaa35b71775790a3e8ca67e9d1b48e9bd0159f7cf572"
    sha256 cellar: :any, arm64_tahoe:       "d2e791b16419059814d17182e78a14b3a760ab07acfdfd8428b46db0af2c66e6"
    sha256 cellar: :any, arm64_sequoia:     "b6096bb653b317f91a51a8556bf1d0e28102420ec1046f4dfaf078709e9e12ba"
    sha256 cellar: :any, arm64_linux:       "eee24b79ac6bdc0593ad1e8ac3a8a1c398a5db3094d55b02bd46332bcba9d0e6"
    sha256 cellar: :any, x86_64_linux:      "477c0b0f4a174d5121b9b319960a9349a68c8139423f64e47012a6319ccfcfa1"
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
