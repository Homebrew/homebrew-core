class AklompBase64 < Formula
  desc "Fast Base64 stream encoder/decoder in C99, with SIMD acceleration"
  homepage "https://github.com/aklomp/akbase64"
  url "https://github.com/aklomp/akbase64/archive/refs/tags/v0.6.1.tar.gz"
  sha256 "6d1c8284d9d946e21972a56925d9283cd16d679019627c40eb7708c0b73c6550"
  license "BSD-2-Clause"
  compatibility_version 1

  bottle do
    manifest_sha256 "1c3f218fd48205cc6dfb17e0ab0f81369cfd86b683e2197f36324dbf5214df0d"
    sha256 cellar: :any, arm64_golden_gate: "d0a284f863fec303d8691f8a57d5230276894a1ac0c63f9cdef94c8832f11457"
    sha256 cellar: :any, arm64_tahoe:       "7624b815fffd4826bb7cb0d7a56b2b17bf935f1c902a93a7560443eae20ddfbf"
    sha256 cellar: :any, arm64_sequoia:     "90b9e0fe74badbdf26542fbbfc35d315b13be7a07c04c0de1f749bdabbf9487c"
    sha256 cellar: :any, arm64_linux:       "8091b7963ea7e8a475094ff6433a5341740151a532b6daf113e607ac8fb27d68"
    sha256 cellar: :any, x86_64_linux:      "e36f864601af6129a0779567a5493a191e15067c6a4ef08959286d03600c0b64"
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
