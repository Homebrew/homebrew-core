class Wasmedge < Formula
  desc "Lightweight, high-performance, and extensible WebAssembly runtime"
  homepage "https://WasmEdge.org/"
  url "https://github.com/WasmEdge/WasmEdge/releases/download/0.19.0/WasmEdge-0.19.0-src.tar.gz"
  sha256 "df6ba6556abe7bd7290ea9e4e9c581bfd3908a125b74ce19a9a561eb1e1e5e2c"
  license "Apache-2.0"
  head "https://github.com/WasmEdge/WasmEdge.git", branch: "master"

  bottle do
    manifest_sha256 "6751775f513f17185681eee8bbf68489b21de92552fbb452e625c4af50c18ca5"
    sha256 cellar: :any, arm64_golden_gate: "9fbdb5f1bde05ad3e2ddf7319e22309b457fac89e5453728a0c9d82ff9487714"
    sha256 cellar: :any, arm64_tahoe:       "5cf6ff8fd6c070434653fd447fd58d4e17f705f13920870138b9136ed47bbef8"
    sha256 cellar: :any, arm64_sequoia:     "9f319a6965c657021475a84218de7fbbfc9b2a5645c149cc400de653d7f931ec"
    sha256 cellar: :any, arm64_linux:       "37d1c7124e5a78db87c411bf1df135fe399595ea01948902fc195df8f71fbb98"
    sha256 cellar: :any, x86_64_linux:      "01540a53fadfb0cc10ad9880eb7d574db8f04ff7ce7ea917d908fa6520ce82de"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "fmt"
  depends_on "lld"
  depends_on "llvm"
  depends_on "spdlog"
  depends_on "tree-sitter"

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
