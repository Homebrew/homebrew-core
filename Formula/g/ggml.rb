class Ggml < Formula
  desc "Tensor library for machine learning"
  homepage "https://github.com/ggml-org/ggml"
  url "https://github.com/ggml-org/ggml/archive/refs/tags/v1.3.0.tar.gz"
  sha256 "23607509b44d9a6ced6f0ebfbc19505c014a47395e8edd1082b1a9fc61322832"
  license "MIT"
  compatibility_version 2
  head "https://github.com/ggml-org/ggml.git", branch: "master"

  bottle do
    manifest_sha256 "37c2c2164efebb7a1ea37e1993dc620adc190006df82fb9c5cefa02dc8469a0a"
    sha256 arm64_golden_gate: "afe6cc8b04668a1c6c7759032d24dcdc8f5785f59a38e7a234b43084aef922e9"
    sha256 arm64_tahoe:       "06c5e7ca52e3f5e56e61a43bf7c50c7991ff63a01964d968cd06094fe2dc3cac"
    sha256 arm64_sequoia:     "8273dadb1c28d0033cd5ea418c51782a018ca4c792be3c04f142619239f1678b"
    sha256 arm64_linux:       "23d0ee28edda5e8d92e7a12de35909437a9d3975097c319574e3f5370193d8b4"
    sha256 x86_64_linux:      "af6ec776b22ebdeced913e725e4d841779f4c99973ee1d3bd0deab54f4def5cf"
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

  # Lengthy test so not worth installing. Shorter examples/tests haven't been ported to new DL backend
  resource "test-backend-ops.cpp", :test do
    url "https://raw.githubusercontent.com/ggml-org/ggml/refs/tags/v1.3.0/tests/test-backend-ops.cpp"
    sha256 "61e794ae876de16354fe78d3de66c7edf6ff93fd5f8768d427411a0166754dac"

    livecheck do
      formula :parent
    end
  end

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
  end

  test do
    testpath.install resource("test-backend-ops.cpp")

    (testpath/"CMakeLists.txt").write <<~CMAKE
      cmake_minimum_required(VERSION 4.0)
      project(test LANGUAGES CXX)
      set(CMAKE_CXX_STANDARD 17)
      find_package(ggml REQUIRED)
      add_executable(test test-backend-ops.cpp)
      target_link_libraries(test PRIVATE ggml::ggml)
    CMAKE

    ENV.method(DevelopmentTools.default_compiler).call if OS.linux? && Hardware::CPU.arm?

    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    assert_match(/[1-9] backends passed/, shell_output("./build/test -o ABS"))
  end
end
