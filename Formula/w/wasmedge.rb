class Wasmedge < Formula
  desc "Lightweight, high-performance, and extensible WebAssembly runtime"
  homepage "https://WasmEdge.org/"
  url "https://github.com/WasmEdge/WasmEdge/releases/download/0.18.2/WasmEdge-0.18.2-src.tar.gz"
  sha256 "952fa2b46225c44e5f41791f8b1341b93fe363c866e71a4ea0f7dfe052a73d8c"
  license "Apache-2.0"
  head "https://github.com/WasmEdge/WasmEdge.git", branch: "master"

  bottle do
    manifest_sha256 "8ce703a5ae2f7447cd8db63fead625f523927310c7c0515ac010994539215c70"
    sha256 cellar: :any, arm64_golden_gate: "9aa52d0328de9c912369650d24e0b1c8993b8a9aa8ca8b71cfe6ed0dbabd49c4"
    sha256 cellar: :any, arm64_tahoe:       "1c748664b57377bb01edcfd9e5afc2b037c36f751567316b08521fec22ae3f21"
    sha256 cellar: :any, arm64_sequoia:     "23211d25b15bb378aaf2845f887606c6393e69c3a7eaf94042d812c2a65e70bb"
    sha256 cellar: :any, arm64_linux:       "9704a8d5893d1a078a694156a8e05bd41645759cf1b30de7fb82d4ad1abf39e2"
    sha256 cellar: :any, x86_64_linux:      "12b39c519142187f8c86a9a720fc669b3576f13f59c7615d64dac9fdb74a4aa6"
  end

  depends_on "cmake" => :build
  depends_on "fmt"
  depends_on "lld"
  depends_on "llvm"
  depends_on "spdlog"

  # fmt 12.2 dropped operator~ on uint128_fallback; upstream fix not in 0.17.1.

  deny_network_access!

  def install
    # Use CMAKE_BUILD_WITH_INSTALL_RPATH to keep versioned LLVM in RPATH on Linux
    args = ["-DCMAKE_BUILD_WITH_INSTALL_RPATH=ON"] if OS.linux?

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    # sum.wasm was taken from wasmer.rb
    wasm = ["0061736d0100000001070160027f7f017f030201000707010373756d00000a09010700200020016a0b"].pack("H*")
    (testpath/"sum.wasm").write(wasm)
    assert_equal "3\n",
      shell_output("#{bin}/wasmedge --reactor #{testpath}/sum.wasm sum 1 2")
  end
end
