class SpirvLlvmTranslator < Formula
  desc "Tool and a library for bi-directional translation between SPIR-V and LLVM IR"
  homepage "https://github.com/KhronosGroup/SPIRV-LLVM-Translator"
  url "https://github.com/KhronosGroup/SPIRV-LLVM-Translator/archive/refs/tags/v23.1.4.tar.gz"
  sha256 "8fdf6e9f1991b883af31e7592bb535f7191a1f24438ad8b833099a0989725e86"
  license "Apache-2.0" => { with: "LLVM-exception" }
  compatibility_version 2

  bottle do
    manifest_sha256 "01ef047914aa19ef893a5ccf49cfed56a5240aa745e58505794cafa4574c06b5"
    sha256 cellar: :any, arm64_golden_gate: "4f0336bbc9310cf2e946dea1c72394d3b8e4f199d9ed13803be394b1156cc719"
    sha256 cellar: :any, arm64_tahoe:       "8f16f9f5d8151bdad0a0e90350e4baf18bfb1cbafb39625d15be72a4edc36926"
    sha256 cellar: :any, arm64_sequoia:     "a53a4771b179f1ddec63266286959ac6eb48f314563fd9f327e54e38115ee9b1"
    sha256 cellar: :any, arm64_linux:       "a0d863161b72ceeb95a7483a3167c814cf02ec3b56d71f473862d3a959a29d02"
    sha256 cellar: :any, x86_64_linux:      "e391c370c6f60a18086e1023ef3f99528972bb6d6d0cdd06bd1747f9f52ff31f"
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
