class Streamvbyte < Formula
  desc "Fast integer compression in C"
  homepage "https://fast-pack.github.io/streamvbyte/"
  url "https://github.com/fast-pack/streamvbyte/archive/refs/tags/v3.3.1.tar.gz"
  sha256 "a27470a28eb32b1cbb51726732503b17cc913f302bc2ad304d26c17e73bda5b9"
  license "Apache-2.0"
  head "https://github.com/fast-pack/streamvbyte.git", branch: "master"

  bottle do
    manifest_sha256 "824cbdd590d6bd42d0716d4fbf48590bc4709ea3c03b8f617c9b6328c3ba6cdf"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "df8e725ff1fd3eca60ed59a27246a099ce0baf316a7a86fc82f10bf4b073bf49"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "482ec99b8fc6f9d8ca00c47a99a3e4386d8b42af5befaf4f3866121816b471cf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7b9176d7b1e41c9ced2c7a80e0a24f32b3413dc5878f46bf77f8774451c9d755"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ebc016bdac50b42b25cab6ec7ee39fb18f822d4fed4d9897206045c867d604df"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "437082ce3385b0f2352d8fdb8d568c15aef9056a7400b15bddeff2b704e11433"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    # Skip downloading CPM which we don't need
    inreplace "CMakeLists.txt", "include(cmake/CPM.cmake)", ""

    system "cmake", "-S", ".", "-B", "build", "-DCMAKE_POLICY_VERSION_MINIMUM=3.5", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    pkgshare.install "examples/example.c"
  end

  test do
    system ENV.cc, pkgshare/"example.c", "-I#{include}", "-L#{lib}", "-lstreamvbyte", "-o", "test"
    system testpath/"test"
  end
end
