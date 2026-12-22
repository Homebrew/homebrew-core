class Streamvbyte < Formula
  desc "Fast integer compression in C"
  homepage "https://fast-pack.github.io/streamvbyte/"
  url "https://github.com/fast-pack/streamvbyte/archive/refs/tags/v3.2.3.tar.gz"
  sha256 "baf4adb2b4b6ea574bcde17fde88fbcff9408a89add757ab56c8fb6f3c774533"
  license "Apache-2.0"
  head "https://github.com/fast-pack/streamvbyte.git", branch: "master"

  bottle do
    manifest_sha256 "a706c3074fda825e6f5d517e3dcfbcb393fd4d2285019c552964383fb6adf9c1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "dfc031cc05538d4915558631f9a6bed90db3b869e5144e5fd8c1a30b6fde27f9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f76a3271dca176dc0a2e419c777880dc32c43aca156881be383e93c95a53e10a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f275bb0116f8f278070f3d1697ac087a3bebef371d7c6345e8be07c85a576318"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8a2efff496f04de8650805e28b5e3f9e10c896914d3c84248b4a446f571ef9ed"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "9ff60be32d90c6612521ed4b2d72b8b2f1f62a318b6b72157b3f6519a84091ed"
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
