class Streamvbyte < Formula
  desc "Fast integer compression in C"
  homepage "https://fast-pack.github.io/streamvbyte/"
  url "https://github.com/fast-pack/streamvbyte/archive/refs/tags/v3.3.2.tar.gz"
  sha256 "c072f50586f247beaf6bd9c577f36dee7417a0157cbe0a1f03903a963ccc4c5d"
  license "Apache-2.0"
  head "https://github.com/fast-pack/streamvbyte.git", branch: "master"

  bottle do
    manifest_sha256 "ced162a8adb9f95c991a4ff9cee9fabd1e7507652e9c6bbea59954d5c2fcef06"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "20fe9bc0323cb3f4b91a66008e674a9454c34018904f0ad0c119e058fff46ba6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "dd61af282823a066e2bc927faf40095df4e111280a263f89afd1abef005f5dcc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "212a0a1f95e1a1263eea46b2a8ae4552dc9490469378f9af3129c366937b86af"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6904b09bc134aaaac03633082c7150a9bf8bef9ba80a3f2d3d491834ce47c9bf"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "86c6cee7256316b0f052688fe0f66c1ba28138caf7c08b5bd9031d6dfde3a5b1"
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
