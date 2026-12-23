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
    manifest_sha256 "d14e0805bba245017857412e6b82a62b251ccff02ce72fd51e1cf1c33cc81099"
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
