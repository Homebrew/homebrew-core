class AwsCIo < Formula
  desc "Event driven framework for implementing application protocols"
  homepage "https://github.com/awslabs/aws-c-io"
  url "https://github.com/awslabs/aws-c-io/archive/refs/tags/v1.1.5.tar.gz"
  sha256 "011fbb286f96a1fa937ca98173a7680b5156e87856c8a9dcbba5169f6f93757a"
  license "Apache-2.0"
  compatibility_version 3

  bottle do
    manifest_sha256 "5e4275747f7f6939627bf6bf072dc25cd375843ddbbdcc265e308456a6e9cda2"
    sha256 cellar: :any, arm64_golden_gate: "5aa9cf15477df07d6f4fe8cfd68cca0bcfc491b5be08bfeba49258389470de77"
    sha256 cellar: :any, arm64_tahoe:       "13a24f94200b8bf86be735314881cf2245f83cfc1f5f42e74539018e5cd5ecab"
    sha256 cellar: :any, arm64_sequoia:     "597b20bc5b6b83823ce625b4ca29321d1c7a9ec2c457dca18dd4370dc649a35f"
    sha256 cellar: :any, arm64_linux:       "0f2962726f3b6e7e06e4d8c10efc755022576262e3e8ff03bfb6f83fc86d9c85"
    sha256 cellar: :any, x86_64_linux:      "9b43d9bdb0dc7a65750e21c66ac2f1ef9c908d74f97a4c55a5e7a4c9b8c7a3ad"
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
