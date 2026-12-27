class Libclc < Formula
  desc "Implementation of the library requirements of the OpenCL C programming language"
  homepage "https://libclc.llvm.org/"
  url "https://github.com/llvm/llvm-project/releases/download/llvmorg-23.1.8/llvm-project-23.1.8.src.tar.xz"
  sha256 "3c29e3e3f31b01df916fabbbf3590bb1901e6e88f96daa1891f9722a33916433"
  license "Apache-2.0" => { with: "LLVM-exception" }
  compatibility_version 1

  livecheck do
    url :stable
    regex(/^llvmorg[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "20d11e3bdc5bc87fe5b72dae4b0f9c6bad22bc0ec068870e4865a4753eacc5f3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0378e6f578174ca6025c41e04b15961aafe01e3a5f3669ccfb9be91c114050ae"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0378e6f578174ca6025c41e04b15961aafe01e3a5f3669ccfb9be91c114050ae"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "64386e1408fd33a9aa5d4e01d0ea79d31d109efcff04e0a3561f4ca78b64c23e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "87cc66eb5a75bc3723554adbca8d4bf93d70744f102e74cfe670b80d0f339040"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "664e82f71ec9ba42247f19e290a7139a52d270562fc7784e1cc16f7b22bf187f"
  end

  depends_on "cmake" => :build
  depends_on "llvm" => [:build, :test]
  depends_on "spirv-llvm-translator" => :build

  deny_network_access!

  def install
    targets = %w[
      amdgcn-amd-amdhsa-llvm
      nvptx64-nvidia-cuda
      spirv32-unknown-unknown
      spirv64-unknown-unknown
      spirv32-unknown-vulkan
      spirv64-unknown-vulkan
    ]

    # Targets are cross-compiled and incompatible with shim-injected flags like `-march`/`-mbranch-protection`
    args = ["-DCMAKE_CLC_COMPILER=#{formula_opt_bin("llvm")}/clang"]

    targets.each do |target|
      builddir = "build-#{target}"
      system "cmake", "-S", "libclc", "-B", builddir, "-DLLVM_DEFAULT_TARGET_TRIPLE=#{target}", *args, *std_cmake_args
      system "cmake", "--build", builddir
      system "cmake", "--install", builddir
    end

    # Restore a minimal pkgconfig file needed by Mesa
    (share/"pkgconfig/libclc.pc").write <<~PC
      libexecdir=#{opt_share}/clc

      Name: libclc
      Description: Library requirements of the OpenCL C programming language
      Version: #{version}
    PC
  end

  test do
    # https://github.com/llvm/llvm-project/blob/main/libclc/test/integer/add_sat.cl
    (testpath/"add_sat.cl").write <<~C
      char test_char(char x, char y) {
        return add_sat(x, y);
      }
    C

    target = "amdgcn-amd-amdhsa-llvm"
    clang_args = %W[
      --target=#{target}
      -mcpu=gfx900
      --libclc-lib=:#{share}/clc/#{target}/libclc.bc
      -cl-std=CL3.0
      -O2
      -fno-discard-value-names
      -emit-llvm
      -S
    ]
    llvm_bin = formula_opt_bin("llvm")

    system llvm_bin/"clang", *clang_args, "./add_sat.cl"
    ir = File.read("add_sat.ll")
    assert_match("target triple = \"#{target}\"", ir)
    assert_match(/define .* @test_char\(/, ir)
  end
end
