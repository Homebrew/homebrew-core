class Nanoarrow < Formula
  desc "Helpers for Arrow C Data & Arrow C Stream interfaces"
  homepage "https://arrow.apache.org/nanoarrow"
  url "https://github.com/apache/arrow-nanoarrow/releases/download/apache-arrow-nanoarrow-0.10.0/apache-arrow-nanoarrow-0.10.0.tar.gz"
  sha256 "3320e2d5f03408d84626e386fd3265a6f318e897c25a2ebae2c7aebf2f80a2c8"
  license "Apache-2.0"
  compatibility_version 1

  bottle do
    manifest_sha256 "85ca0f1c0ba471a11479d7ad166168af787307f0f83daeb971de24be3b8805ad"
    sha256 cellar: :any, arm64_golden_gate: "780e164ada52675657303da051d33a1df0376aa6e04879fb65ce05a4105407a1"
    sha256 cellar: :any, arm64_tahoe:       "c6941d855930c72dc89ce89906c362fde7694fbc58ced76613ec680b329b2f49"
    sha256 cellar: :any, arm64_sequoia:     "678e8cc59c8832fa9043e6e3520fb5287d445f9b6a7fbd2dc8f522603fefd2bf"
    sha256 cellar: :any, arm64_linux:       "86eec646ea439b8941e8b69de16174015faddf13d7479b610d9cfe327ddbfcc3"
    sha256 cellar: :any, x86_64_linux:      "d58bb6915aa56011b44d9bd4f64292eeb6fcdaaeb71ec83f23d8ce81442b8a13"
  end

  depends_on "cmake" => :build
  depends_on "flatcc"

  deny_network_access!

  def install
    args = %W[
      -DCMAKE_INSTALL_RPATH=#{rpath}
      -DNANOARROW_FLATCC_ROOT_DIR=#{formula_opt_prefix("flatcc")}
      -DNANOARROW_IPC=ON
    ]
    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <nanoarrow/nanoarrow.h>

      int main() {
        ArrowBufferAllocatorDefault();
        return 0;
      }
    C
    system ENV.cc, "test.c", "-L#{lib}", "-lnanoarrow_shared", "-o", "test"
    system "./test"

    # Test IPC functionality
    (testpath/"test_ipc.c").write <<~C
      #include <nanoarrow/nanoarrow.h>
      #include <nanoarrow/nanoarrow_ipc.h>

      int main() {
        struct ArrowIpcInputStream input;
        input.release = NULL;
        return 0;
      }
    C
    system ENV.cc, "test_ipc.c", "-L#{lib}", "-lnanoarrow_shared", "-lnanoarrow_ipc_shared", "-o", "test_ipc"
    system "./test_ipc"
  end
end
