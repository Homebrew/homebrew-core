class Proxygen < Formula
  desc "Collection of C++ HTTP libraries"
  homepage "https://github.com/meta/proxygen"
  url "https://github.com/meta/proxygen/releases/download/v2026.11.30.00/proxygen-v2026.11.30.00.tar.gz"
  sha256 "4335ae4fab2a7c2ff34ed596e18ee3900d72eb9146e9dd6dd3e634c62b1a25ee"
  license "BSD-3-Clause"
  head "https://github.com/meta/proxygen.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "6707ab79123429bb44ddaea63bd6b13e8de46028b1627234cbac51d1b06f6bec"
    sha256 cellar: :any, arm64_golden_gate: "d51b46bc9bdb8ccb64db8d0b11028d5451be4240d80947f10e23c6e7001c8716"
    sha256 cellar: :any, arm64_tahoe:       "b0d8e9e082caa1446bbf29f53a4ba046b2c24bbe4358dad38a0820f634e6a0e2"
    sha256 cellar: :any, arm64_sequoia:     "e44c6f34c8094e651050ab910273ade29711368be1b2e1c9b1d81bd8ca7c3e93"
    sha256 cellar: :any, arm64_linux:       "5f84b174c339f5e97c56943afeb3e6992fc3e51d6f6d633320791bec15088202"
    sha256 cellar: :any, x86_64_linux:      "502d8ab0012576e0cccb9d1d815a0591488a7b89a1fe298a8f2d2c95775c7991"
  end

  depends_on "boost" => :build
  depends_on "cmake" => :build
  depends_on "c-ares"
  depends_on "fizz"
  depends_on "fmt"
  depends_on "folly"
  depends_on "gflags"
  depends_on "glog"
  depends_on "mvfst"
  depends_on "openssl@4"
  depends_on "wangle"
  depends_on "zstd"

  uses_from_macos "gperf" => :build
  uses_from_macos "python" => :build

  on_linux do
    depends_on "zlib-ng-compat"
  end

  conflicts_with "hq", because: "both install `hq` binaries"

  allow_network_access! :test

  def install
    # FIXME: shared libraries are currently broken
    # Issue ref: https://github.com/meta/proxygen/issues/599
    args = ["-DBUILD_SHARED_LIBS=OFF", "-DCMAKE_INSTALL_RPATH=#{rpath}"]
    if OS.mac?
      args += [
        "-DCMAKE_EXE_LINKER_FLAGS=-Wl,-dead_strip_dylibs",
        "-DCMAKE_SHARED_LINKER_FLAGS=-Wl,-dead_strip_dylibs",
      ]
    end

    system "cmake", "-S", ".", "-B", "_build", *args, *std_cmake_args
    system "cmake", "--build", "_build"
    system "cmake", "--install", "_build"
  end

  test do
    port = free_port
    pid = spawn(bin/"proxygen_echo", "--http_port", port.to_s)
    sleep 30
    system "curl", "-v", "http://localhost:#{port}"
  ensure
    Process.kill "TERM", pid
  end
end
