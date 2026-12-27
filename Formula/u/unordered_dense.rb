class UnorderedDense < Formula
  desc "Hashmap and hashset based on robin-hood backward shift deletion"
  homepage "https://github.com/martinus/unordered_dense"
  url "https://github.com/martinus/unordered_dense/archive/refs/tags/v5.5.0.tar.gz"
  sha256 "12ce4229a1efd4cac2c542ad85c3d67b611bfdbdee7a66be289ca688d94d734f"
  license "MIT"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "a9ba977fa68155f115f1929b37e794b771c82387ea9e74d3f216965745af2891"
    sha256 cellar: :any_skip_relocation, all: "5a2575f2545f16cc61509006082aed884ad98cde7c771be96c124d12b8e9a03e"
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
