class SpirvTools < Formula
  desc "API and commands for processing SPIR-V modules"
  homepage "https://github.com/KhronosGroup/SPIRV-Tools"
  url "https://github.com/KhronosGroup/SPIRV-Tools/archive/refs/tags/vulkan-sdk-1.4.370.0.tar.gz"
  sha256 "0be17a836252c1337b9a9a77a77d3d9fcc7bf6f6c9b13b8c5106639b96a838a7"
  license "Apache-2.0"
  version_scheme 1
  compatibility_version 1
  head "https://github.com/KhronosGroup/SPIRV-Tools.git", branch: "main"

  livecheck do
    url :stable
    regex(/^(?:vulkan[._-])?sdk[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "0f2bb50f856f3c9436e8a5868d6f253a1cca73287c4d0af3f5da8d32f83a108d"
    sha256 cellar: :any, arm64_golden_gate: "4307d253d7645408a3694cf0609bec605edf13225702f30db227c141479df77c"
    sha256 cellar: :any, arm64_tahoe:       "a2043c527c13c8de21da81c96a67202b364dc3c938c15aa54d0cfc64b4af94ef"
    sha256 cellar: :any, arm64_sequoia:     "0e75973d0d4c58585e857ebd2038889a65e09719eaef4a0e18e6a7ceb79728a1"
    sha256 cellar: :any, arm64_linux:       "5c2851e52277d99e59cf1c7f981678187536d18d7eb63724ad70cf0f57f65295"
    sha256 cellar: :any, x86_64_linux:      "313db6681da70c5a45b4627f38f01ac6117a1dad3d34fe54c09f29bac0e79c6c"
  end

  depends_on "cmake" => :build
  depends_on "spirv-headers" => :build

  uses_from_macos "python" => :build

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build",
                    "-DCMAKE_INSTALL_RPATH=#{rpath}",
                    "-DBUILD_SHARED_LIBS=ON",
                    "-DPython3_EXECUTABLE=#{which("python3")}",
                    "-DSPIRV-Headers_SOURCE_DIR=#{formula_opt_prefix("spirv-headers")}",
                    "-DSPIRV_SKIP_TESTS=ON",
                    "-DSPIRV_TOOLS_BUILD_STATIC=OFF",
                    *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    (libexec/"examples").install "examples/cpp-interface/main.cpp"
  end

  test do
    cp libexec/"examples/main.cpp", "test.cpp"

    args = if OS.mac?
      ["-lc++"]
    else
      ["-lstdc++", "-lm"]
    end

    system ENV.cc, "-o", "test", "test.cpp", "-std=c++11", "-I#{include}", "-L#{lib}",
                   "-lSPIRV-Tools", "-lSPIRV-Tools-link", "-lSPIRV-Tools-opt", *args
    system "./test"
  end
end
