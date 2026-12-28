class Gtl < Formula
  desc "Greg's Template Library of useful classes"
  homepage "https://github.com/greg7mdp/gtl"
  url "https://github.com/greg7mdp/gtl/archive/refs/tags/v1.3.1.tar.gz"
  sha256 "7252bddc62a9075c9f5935c8348715244a8c7573ba95eccf1ce396f67deb11b2"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "1ba8d6a249d8d1121a27f11716b544e4e02b9dd3b600ce3fd11351f372351052"
    sha256 cellar: :any_skip_relocation, all: "dbbffe17a2f60c8f527ad4de3dcf24eae078d05df6b2694724649257baddf846"
  end

  depends_on "boost" => :build
  depends_on "cmake" => :build

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", "-DGTL_BUILD_TESTS=OFF", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    pkgshare.install "examples/btree"
  end

  test do
    cp_r Dir[pkgshare/"btree/*"], testpath
    system ENV.cxx, "btree.cpp", "-std=c++20", "-I#{include}", "-o", "test"
    system "./test"
  end
end
