class Nanoarrow < Formula
  desc "Helpers for Arrow C Data & Arrow C Stream interfaces"
  homepage "https://arrow.apache.org/nanoarrow"
  url "https://github.com/apache/arrow-nanoarrow/releases/download/apache-arrow-nanoarrow-0.10.0/apache-arrow-nanoarrow-0.10.0.tar.gz"
  sha256 "3320e2d5f03408d84626e386fd3265a6f318e897c25a2ebae2c7aebf2f80a2c8"
  license "Apache-2.0"
  compatibility_version 1

  bottle do
    rebuild 1
    manifest_sha256 "6d25e9e4ccf1d9b45919449a1a4e0afbe71d544157500225ff53921bd49b7a80"
    sha256 cellar: :any, arm64_golden_gate: "a9cf515ce719208286d7711e11310d2e17e494b53e903637e32d213c9ff59d4d"
    sha256 cellar: :any, arm64_tahoe:       "05e38f5f26b17f039c6b44dbda1f9808ed840b2e79e8f4eae668ad4c57852bf2"
    sha256 cellar: :any, arm64_sequoia:     "2dbc5294a93664ec30176212ce50918e856ffb76e4ba8de888ad21eec297ff08"
    sha256 cellar: :any, arm64_linux:       "f70a15dd725d21f7b631d0599539c9f7061ef452ef67c370c28961068268d7de"
    sha256 cellar: :any, x86_64_linux:      "29f62d89306b9b292d0b2fcb8f0caf3b738e2c569188b4238caefbfe24f1bff5"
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
