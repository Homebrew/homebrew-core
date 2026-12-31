class Ggml < Formula
  desc "Tensor library for machine learning"
  homepage "https://github.com/ggml-org/ggml"
  url "https://github.com/ggml-org/ggml/archive/refs/tags/v1.4.0.tar.gz"
  sha256 "73189376d02d4df570a08c0a7a6bfedaecb80a45fcff24311cbc622f3c048575"
  license "MIT"
  compatibility_version 2
  head "https://github.com/ggml-org/ggml.git", branch: "master"

  bottle do
    manifest_sha256 "623d403e141585b421cf3d2588b9a5748beca8df590758ed1d3362ef29d62ab8"
    sha256 arm64_golden_gate: "3b36fee859c43b3fff1d1dcf03d9c5a660dd9eff72ebb076c09dfb8e5ebd6705"
    sha256 arm64_tahoe:       "16923b3ecd09919b48e6f3a86007c4fbdc314a98c1b02055f436e990db326992"
    sha256 arm64_sequoia:     "5b2fe178a2385a46ee3f83fe1f09dcd387d36067b3f457f724b4e35b758791aa"
    sha256 arm64_linux:       "4db677a7b9ac1b1e4f24ee0cb92b5a377632e6edec4e4a497bf459ed2303c734"
    sha256 x86_64_linux:      "ee4a365263bda1bbe5c418d81c47413a1dd17363a23fe38e3038969a42b6dde5"
  end

  depends_on "cmake" => [:build, :test]

  on_macos do
    depends_on "libomp"
  end

  on_linux do
    depends_on "pkgconf" => :build
    depends_on "openblas"
    depends_on "shaderc"
    depends_on "spirv-headers"
    depends_on "vulkan-loader"
  end

  on_arm do
    fails_with :gcc do
      version "13"
      cause "error: invalid feature modifier 'sme' in '-march=armv9.2-a+dotprod+i8mm+nosve+sme'"
    end
  end

  # These were previously provided by `llama.cpp`
  link_overwrite "include/ggml*", "include/gguf.h", "lib/cmake/ggml/", "lib/libggml*"

  allow_network_access! :test

  def install
    # CPU detection is needed to build multiple backends, particularly on ARM (e.g. `-march=armv8.x-a+...`)
    ENV.runtime_cpu_detection

    # Build bottle with Ubuntu GCC 14 rather than indirect brew GCC as latter can impact C++ ABI used
    # TODO: Remove once CI defaults to GCC 14+
    ENV.method(:"gcc-14").call if OS.linux? && Hardware::CPU.arm? && ENV["HOMEBREW_GITHUB_ACTIONS"]

    args = %W[
      -DBUILD_SHARED_LIBS=ON
      -DCMAKE_INSTALL_RPATH=#{rpath}
      -DGGML_ALL_WARNINGS=OFF
      -DGGML_BACKEND_DIR=#{libexec}
      -DGGML_BACKEND_DL=ON
      -DGGML_BLAS=ON
      -DGGML_BUILD_EXAMPLES=OFF
      -DGGML_BUILD_TESTS=OFF
      -DGGML_CCACHE=OFF
      -DGGML_LTO=ON
      -DGGML_NATIVE=OFF
    ]
    args << "-DGGML_CPU_ALL_VARIANTS=ON" if build.bottle?

    # Enabling OpenBLAS for BLAS support and Vulkan for GPU support on Linux
    if OS.linux?
      args += %w[-DGGML_BLAS_VENDOR=OpenBLAS -DGGML_VULKAN=ON]

      # Link Homebrew's shaderc instead of downloading and building a static copy
      inreplace "src/ggml-vulkan/CMakeLists.txt", "include(cmake/shaderc.cmake)\nggml_vk_add_shaderc()", <<~CMAKE
        find_package(PkgConfig REQUIRED)
        pkg_check_modules(SHADERC REQUIRED IMPORTED_TARGET GLOBAL shaderc)
        add_library(ggml-vulkan::shaderc ALIAS PkgConfig::SHADERC)
      CMAKE
    end

    # Not building Metal backend and Sapphire Rapids on Intel macOS
    if OS.mac? && Hardware::CPU.intel?
      args += %w[-DGGML_METAL=OFF -DGGML_METAL_EMBED_LIBRARY=ON]
      inreplace "src/CMakeLists.txt", /^(\s*)(ggml_add_cpu_backend_variant\(sapphirerapids)/, "\\1# \\2"
    end

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
    pkgshare.install "tests"
  end

  test do
    cp_r pkgshare/"tests/test-backend-ops", testpath/"test-backend-ops"
    cp pkgshare/"tests/backend-feature.h", testpath

    (testpath/"CMakeLists.txt").write <<~CMAKE
      cmake_minimum_required(VERSION 4.0)
      project(test LANGUAGES CXX)
      set(CMAKE_CXX_STANDARD 17)
      find_package(ggml REQUIRED)
      add_executable(test
        test-backend-ops/main.cpp
        test-backend-ops/common.cpp
        test-backend-ops/gemm.cpp
        test-backend-ops/conv.cpp
        test-backend-ops/attention.cpp
        test-backend-ops/recurrent.cpp
        test-backend-ops/fusion.cpp
        test-backend-ops/other.cpp
        test-backend-ops/example.cpp)
      target_link_libraries(test PRIVATE ggml::ggml Threads::Threads)
    CMAKE

    ENV.method(DevelopmentTools.default_compiler).call if OS.linux? && Hardware::CPU.arm?

    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    assert_match(/[1-9] backends passed/, shell_output("./build/test -o ABS"))
  end
end
