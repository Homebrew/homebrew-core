class UnorderedDense < Formula
  desc "Hashmap and hashset based on robin-hood backward shift deletion"
  homepage "https://github.com/martinus/unordered_dense"
  url "https://github.com/martinus/unordered_dense/archive/refs/tags/v5.4.0.tar.gz"
  sha256 "76748ef4b3386fa6df5afc3433984bcc37582de7bced8ffbf5f6de04252efb98"
  license "MIT"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "c7c469acfb6d40f062f4b16b2da320ffd9928ad4e2197a349e704f8dd10c68d3"
    sha256 cellar: :any_skip_relocation, all: "a42c93b54b4a28af2b73435f360c7143728a966afd96195030ee2bba58eecee7"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
    pkgshare.install "example"
  end

  test do
    cp pkgshare/"example/main.cpp", testpath
    system ENV.cxx, "-std=c++17", "main.cpp", "-o", "test"
    system "./test"
  end
end
