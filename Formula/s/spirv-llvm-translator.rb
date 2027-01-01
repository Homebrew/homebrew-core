class SpirvLlvmTranslator < Formula
  desc "Tool and a library for bi-directional translation between SPIR-V and LLVM IR"
  homepage "https://github.com/KhronosGroup/SPIRV-LLVM-Translator"
  url "https://github.com/KhronosGroup/SPIRV-LLVM-Translator/archive/refs/tags/v23.1.5.tar.gz"
  sha256 "0cc0713460a560a8a3504a54eeb50c2816c8a75e4d267357c4411d52f9f12612"
  license "Apache-2.0" => { with: "LLVM-exception" }
  compatibility_version 2

  bottle do
    manifest_sha256 "4a08278e47c441ea131c941e021d3dc631d749cdd397acf8cbabf2898caf401c"
    sha256 cellar: :any, arm64_golden_gate: "f8f8d2d4bc688a275328619519c68d2c75562dea89998f9d0b47e197ac893310"
    sha256 cellar: :any, arm64_tahoe:       "2663297ede18b9251edde6777af9cf1f314a59db30232274084c90f5c9c19efc"
    sha256 cellar: :any, arm64_sequoia:     "a2fb692eb87fc7a87d0350334c0e3fc8239c48f1451acae53c532c804ce3cec4"
    sha256 cellar: :any, arm64_linux:       "2cb2fe7db42b5aaa205091ddf42759b22472e0107bd21a7422a4fbb842f3fdc0"
    sha256 cellar: :any, x86_64_linux:      "60bc1ba8f087f28b9a665b46ef4c8d2fe37e39aae1dafd4a825da53451ca2beb"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "llvm"

  resource "spirv-headers" do
    # Match the upstream spirv-headers-tag.conf.
    url "https://github.com/KhronosGroup/SPIRV-Headers/archive/5c6004e758e0c80185ef2cee93ae5c10fa342a5b.tar.gz"
    version "5c6004e758e0c80185ef2cee93ae5c10fa342a5b"
    sha256 "cc1bdb9d3ecee75c00eab4e60387909d27152ec5f13ac928ee984ae952b6f70c"

    livecheck do
      url "https://raw.githubusercontent.com/KhronosGroup/SPIRV-LLVM-Translator/refs/tags/v#{LATEST_VERSION}/spirv-headers-tag.conf"
      regex(/^(\h{40})$/i)
    end
  end

  def llvm
    dep("llvm").to_formula
  end

  deny_network_access!

  def install
    resource("spirv-headers").stage(buildpath/"spirv-headers")
    ENV.append "LDFLAGS", "-Wl,-rpath,#{rpath(target: llvm.opt_lib)}" if OS.linux?
    system "cmake", "-S", ".", "-B", "build",
                    "-DBUILD_SHARED_LIBS=ON",
                    "-DCCACHE_ALLOWED=OFF",
                    "-DCMAKE_INSTALL_RPATH=#{rpath}",
                    "-DLLVM_BUILD_TOOLS=ON",
                    "-DLLVM_EXTERNAL_SPIRV_HEADERS_SOURCE_DIR=#{buildpath}/spirv-headers",
                    *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.ll").write <<~LLVM
      target datalayout = "e-i64:64-v16:16-v24:32-v32:32-v48:64-v96:128-v192:256-v256:256-v512:512-v1024:1024"
      target triple = "spir64-unknown-unknown"

      define spir_kernel void @foo() {
        ret void
      }
    LLVM
    system llvm.opt_bin/"llvm-as", "test.ll"
    system bin/"llvm-spirv", "test.bc"
    assert_path_exists testpath/"test.spv"
  end
end
