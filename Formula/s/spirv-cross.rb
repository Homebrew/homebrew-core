class SpirvCross < Formula
  desc "Performing reflection and disassembling SPIR-V"
  homepage "https://github.com/KhronosGroup/SPIRV-Cross"
  url "https://github.com/KhronosGroup/SPIRV-Cross/archive/refs/tags/vulkan-sdk-1.4.370.0.tar.gz"
  sha256 "b18cbcbc564ba21853e2d77956de949157cf70cf50928a7f97a5287e70494093"
  license all_of: [
    "Apache-2.0",
    "MIT",
    "CC-BY-4.0",
    "MIT-Khronos-old",
  ]
  version_scheme 1
  head "https://github.com/KhronosGroup/SPIRV-Cross.git", branch: "main"

  livecheck do
    url :stable
    regex(/^(?:vulkan[._-])?sdk[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "084039fa24e34dc737d627840c69a3bdabb97b9723bdc1000d57123d65ed36dc"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "69055b189fb6ce3c93de567fcff3baddaf854c7b925498f637b5dd491cea35f5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8c43e35423c6254ba2391c72d88552d89fc2c969db8e40d6de329978afd6dc3a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6bd3724bc2fc6f4ac701a18efa4f8466819599d56c4263f038c7161aea906b41"
    sha256 cellar: :any,                 arm64_linux:       "f37f635c43dd04388e9188d8eebfcc22b226b78e762a13ade435f1a0b328b904"
    sha256 cellar: :any,                 x86_64_linux:      "a40c079bcea4761556cf627531ae98e4bc84e02b3e9325eb8e02a0bd30bea30a"
  end

  depends_on "cmake" => :build
  depends_on "glm" => :test
  depends_on "glslang" => :test

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    # required for tests
    prefix.install "samples"
    (include/"spirv_cross").install Dir["include/spirv_cross/*"]
  end

  test do
    cp_r Dir[prefix/"samples/cpp/*"], testpath

    inreplace "Makefile", "-I../../include", "-I#{include}"
    inreplace "Makefile", "../../spirv-cross", bin/"spirv-cross"
    inreplace "Makefile", "glslangValidator", formula_opt_bin("glslang")/"glslangValidator"

    # fix technically invalid shader code (#version should be first)
    # allows test to pass with newer glslangValidator
    before = <<~GLSL
      // Copyright 2016-2021 The Khronos Group Inc.
      // SPDX-License-Identifier: Apache-2.0

      #version 310 es
    GLSL

    after = <<~GLSL
      #version 310 es
      // Copyright 2016-2021 The Khronos Group Inc.
      // SPDX-License-Identifier: Apache-2.0

    GLSL

    Dir["*.comp"].each do |shader_file|
      inreplace shader_file, before, after
    end

    system "make", "all"
  end
end
