class S2n < Formula
  desc "Implementation of the TLS/SSL protocols"
  homepage "https://aws.github.io/s2n-tls/usage-guide/"
  url "https://github.com/aws/s2n-tls/archive/refs/tags/v1.7.16.tar.gz"
  sha256 "2e67f618d42bb03c9b96ce6caf071efbba48359bb9c9d65fe1d7ccb3ec301185"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/aws/s2n-tls.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "90f0b7268653137cceba9dbb564e5f70bfe8966a94219c9efb23bc9831fc1c24"
    sha256 cellar: :any, arm64_golden_gate: "cdc3b09ba360555115abb18faed9685b372b830b901a535419d313be97659bb9"
    sha256 cellar: :any, arm64_tahoe:       "95a190b7c6c1d6a0b1123e1aaa45bb9412c5be0f4e66321529d82e68750fc9b5"
    sha256 cellar: :any, arm64_sequoia:     "d1752442ac904635bf3d74c61f5ae1a3404859b560c856e74102424d9d335b05"
    sha256 cellar: :any, arm64_linux:       "3709f004b3ff211c7e6a33dc4c4072f3a4133f04645fe7549b4fbbf9b9014742"
    sha256 cellar: :any, x86_64_linux:      "096f8c13dcd27e38ec822e2b2154fb0f7580ed007f407be45470e1963125f0e0"
  end

  depends_on "cmake" => :build
  depends_on "openssl@4"

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build_static", "-DBUILD_SHARED_LIBS=OFF", *std_cmake_args
    system "cmake", "--build", "build_static"
    system "cmake", "--install", "build_static"

    system "cmake", "-S", ".", "-B", "build_shared", "-DBUILD_SHARED_LIBS=ON", *std_cmake_args
    system "cmake", "--build", "build_shared"
    system "cmake", "--install", "build_shared"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <assert.h>
      #include <s2n.h>
      int main() {
        assert(s2n_init() == 0);
        return 0;
      }
    C
    system ENV.cc, "test.c", "-L#{opt_lib}", "-ls2n", "-o", "test"
    ENV["S2N_DONT_MLOCK"] = "1" if OS.linux?
    system "./test"
  end
end
