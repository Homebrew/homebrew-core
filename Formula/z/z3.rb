class Z3 < Formula
  desc "High-performance theorem prover"
  homepage "https://github.com/Z3Prover/z3"
  url "https://github.com/Z3Prover/z3/archive/refs/tags/z3-5.5.0.tar.gz"
  sha256 "9de78863789c12a2ff50e6498634aee51590b022593cddbf03c5b645c53c9ff2"
  license "MIT"
  compatibility_version 7
  head "https://github.com/Z3Prover/z3.git", branch: "master"

  livecheck do
    url :stable
    regex(/z3[._-]v?(\d+(?:\.\d+)+)/i)
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "71654901961f613f3d3334d39277f366a06508fed85e21d730cdd4fc7bf70fc3"
    sha256 cellar: :any, arm64_golden_gate: "48ca749de314acc1c8cea6347f8dc360ee0061709cb5d93bfe21b961c9bbde25"
    sha256 cellar: :any, arm64_tahoe:       "4539d1f215fbe20c08d4c72c1e55d45d20bafbda49d767b043c41b865698b1c0"
    sha256 cellar: :any, arm64_sequoia:     "79a9d16d04f25170a2fcd3713c74aff5f9528933c0341b20e3cb8ad5633b985a"
    sha256 cellar: :any, arm64_linux:       "ec2a2c589a691e4f6fc3b3b528a58a632d7055372dea1222224f1db5f154b25a"
    sha256 cellar: :any, x86_64_linux:      "b545dbefbe6ccd70786e08bbb872ccf906386584c5f8b47fc9d23ef78f1e8f11"
  end

  depends_on "cmake" => :build
  # Has Python bindings but are supplementary to the main library
  # which does not need Python.
  depends_on "python@3.15" => [:build, :test]

  # The following macOS conditional should be the inverse of LLVM's Z3 conditional
  on_ventura :or_older do
    fails_with :clang do
      cause "Requires C++20 std::format, https://developer.apple.com/xcode/cpp/#c++20"
    end
  end

  fails_with :gcc do
    version "12"
    cause "Requires C++20 std::format, https://gcc.gnu.org/gcc-13/changes.html#libstdcxx"
  end

  deny_network_access!

  def install
    args = %W[
      -DZ3_LINK_TIME_OPTIMIZATION=ON
      -DZ3_INCLUDE_GIT_DESCRIBE=OFF
      -DZ3_INCLUDE_GIT_HASH=OFF
      -DZ3_INSTALL_PYTHON_BINDINGS=ON
      -DZ3_BUILD_EXECUTABLE=ON
      -DZ3_BUILD_TEST_EXECUTABLES=OFF
      -DZ3_BUILD_PYTHON_BINDINGS=ON
      -DZ3_BUILD_DOTNET_BINDINGS=OFF
      -DZ3_BUILD_JAVA_BINDINGS=OFF
      -DZ3_USE_LIB_GMP=OFF
      -DPYTHON_EXECUTABLE=#{python3}
      -DCMAKE_INSTALL_PYTHON_PKG_DIR=#{Language::Python.site_packages(python3)}
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    system "make", "-C", "contrib/qprofdiff"
    bin.install "contrib/qprofdiff/qprofdiff"

    pkgshare.install "examples"
  end

  test do
    system ENV.cc, pkgshare/"examples/c/test_capi.c", "-I#{include}",
                   "-L#{lib}", "-lz3", "-o", testpath/"test"
    system "./test"
    assert_equal version.to_s, shell_output("#{python3} -c 'import z3; print(z3.get_version_string())'").strip
  end
end
