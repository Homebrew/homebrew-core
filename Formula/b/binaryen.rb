class Binaryen < Formula
  desc "Compiler infrastructure and toolchain library for WebAssembly"
  homepage "https://webassembly.org/"
  url "https://github.com/WebAssembly/binaryen/archive/refs/tags/version_134.tar.gz"
  sha256 "009e0f68a5a9a688f56c78e0af1610b47cfb7439d7e2eee7791deb63c8eddbcd"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/WebAssembly/binaryen.git", branch: "main"

  livecheck do
    url :stable
    regex(/^version[._-](\d+(?:\.\d+)*)$/i)
  end

  bottle do
    manifest_sha256 "87d6ef10eb9b9b581db5d9b22f5f87b4143c5a3dd2c8a1bed0196d392fcde869"
    sha256 cellar: :any, arm64_golden_gate: "d2e517fddf20873cfbece21b33868a6453b6cbec4b6576919603ec84eafda4fe"
    sha256 cellar: :any, arm64_tahoe:       "7bea0f280649767e3cfef1da0615bdf21f3dcc9a8ba5130abe024a5c7ce11eb7"
    sha256 cellar: :any, arm64_sequoia:     "50a0db23ecdfc177c7ea8d3fc7a58400fd1e6335766481fc095bb9923862969b"
    sha256 cellar: :any, arm64_linux:       "96f1d673df15fe38b6ab8afa6ade10f48331c21b6fa184d767ef3a6c2ff5f482"
    sha256 cellar: :any, x86_64_linux:      "20417622eaaac66ed7b29385be8bc947b37f5845af007473d84322e4bc339efa"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", "-DBUILD_TESTS=false", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    pkgshare.install "test/"
  end

  test do
    system bin/"wasm-opt", "-O", pkgshare/"test/passes/O1_print-stack-ir.wast", "-o", "1.wast"
    assert_match "stacky-help", (testpath/"1.wast").read
  end
end
