class Libdeflate < Formula
  desc "Heavily optimized DEFLATE/zlib/gzip compression and decompression"
  homepage "https://github.com/ebiggers/libdeflate"
  url "https://github.com/ebiggers/libdeflate/archive/refs/tags/v1.27.tar.gz"
  sha256 "ba2050017be82bac2b18b0bb0e27f1991fc2365cbe5ad5582e05371c617ab1cb"
  license "MIT"
  compatibility_version 1

  bottle do
    manifest_sha256 "7b8f966822b00958bfc42f0bc4658ab0ec9799ac2d3f2e617356c0de42c18208"
    sha256 cellar: :any, arm64_golden_gate: "05fc6d89653b9901dbe7b3f062cd081b0d54e51d9be2fe02a97ac522ea1e15ea"
    sha256 cellar: :any, arm64_tahoe:       "0cf0a482f5290ce9ed9cc8e0eb8c8185d5ea7851f7a1ac7dadb3d29897716b6e"
    sha256 cellar: :any, arm64_sequoia:     "5f6f58850d6a03b085349cbe34287dff12a03fcf7e0b0f4658c93d604af87a90"
    sha256 cellar: :any, arm64_linux:       "4924f6cfe6e6645e65c73a7806c9750cb43d100df71fb724955e9f1c65177400"
    sha256 cellar: :any, x86_64_linux:      "71f086d971c4c361956c7d596625a5d5d14b22c83ef3dcba8140048b0912a52c"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"foo").write "test"
    system bin/"libdeflate-gzip", "foo"
    system bin/"libdeflate-gunzip", "-d", "foo.gz"
    assert_equal "test", (testpath/"foo").read
  end
end
