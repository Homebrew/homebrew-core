class AklompBase64 < Formula
  desc "Fast Base64 stream encoder/decoder in C99, with SIMD acceleration"
  homepage "https://github.com/aklomp/akbase64"
  url "https://github.com/aklomp/akbase64/archive/refs/tags/v0.6.1.tar.gz"
  sha256 "6d1c8284d9d946e21972a56925d9283cd16d679019627c40eb7708c0b73c6550"
  license "BSD-2-Clause"
  compatibility_version 1

  bottle do
    manifest_sha256 "0d2f8794d9b270d740a76b933f1d5b2289d512e47c7ac4078f5bddb4dc816bd3"
    sha256 cellar: :any, arm64_golden_gate: "b4af0188c449541a5584963a8522c89e5387e813f1b2afc06840d9e66344578c"
    sha256 cellar: :any, arm64_tahoe:       "754787fcf3e3462ea9ce4e6186957c866ebea6408e8354e9fb5024d46d3cc2fa"
    sha256 cellar: :any, arm64_sequoia:     "06dcaf8789a444da78413294cbfc5f908fd344d76b4397f01475b6a2245ff5d3"
    sha256 cellar: :any, arm64_linux:       "37ed2bd58b934de69f98ce5d18274d7914b1494c7de5e1da5ee34ccbf83aee39"
    sha256 cellar: :any, x86_64_linux:      "04472a4363ee733b7fa440a5331d50d3952d1680a21ba2021b188d3e01899b36"
  end

  depends_on "cmake" => :build

  conflicts_with "base64", because: "both install `base64` binaries"

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build",
                    "-DBUILD_SHARED_LIBS=ON",
                    "-DCMAKE_INSTALL_RPATH=#{rpath}",
                    *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    assert_equal "aGVsbG8=", pipe_output(bin/"base64", "hello", 0).strip
  end
end
